using System.Threading.RateLimiting;
using OrbitFlame.Api.Contracts;
using OrbitFlame.Api.Services;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.ConfigureKestrel(options => options.Limits.MaxRequestBodySize = 16_384);
builder.Services.AddSingleton<ICatalogRepository, CatalogRepository>();
builder.Services.AddSingleton<ResearchService>();
builder.Services.AddSingleton<KnowledgeService>();
builder.Services.AddHttpClient<ExplanationService>();
builder.Services.AddCors(options => options.AddDefaultPolicy(policy => policy
    .WithOrigins(builder.Configuration.GetSection("Cors:Origins").Get<string[]>() ?? [])
    .AllowAnyHeader().AllowAnyMethod()));
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.AddPolicy("explanations", context => RateLimitPartition.GetFixedWindowLimiter(
        context.Connection.RemoteIpAddress?.ToString() ?? "local", _ => new FixedWindowRateLimiterOptions
        { PermitLimit = 12, Window = TimeSpan.FromMinutes(1), QueueLimit = 0 }));
});
var app = builder.Build();
// Fail early if the published catalog or its provenance is invalid.
_ = app.Services.GetRequiredService<ICatalogRepository>();
_ = app.Services.GetRequiredService<KnowledgeService>();
app.UseCors();
app.UseRateLimiter();
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapGet("/api/health", (ICatalogRepository catalog) => Results.Ok(new
    { status = "ok", catalogVersion = catalog.Data.Version, studies = catalog.Data.Investigations.Length }));
app.MapGet("/api/documents", (KnowledgeService knowledge) => Results.Ok(new
    { documents = knowledge.Data.Documents.Select(d => new { d.Id, d.Title, d.InvestigationIds, d.SourceUrl }), passages = knowledge.Data.Passages.Length }));
app.MapGet("/api/documents/{id}/file", (string id, KnowledgeService knowledge) =>
{
    var doc = knowledge.Data.Documents.FirstOrDefault(d => d.Id == id);
    return doc is null ? Results.NotFound() : Results.File(Path.Combine(AppContext.BaseDirectory, "Data", "Documents", doc.FileName),
        "application/pdf", enableRangeProcessing: true);
});
app.MapGet("/api/meta", (ICatalogRepository catalog) => Results.Ok(new
{
    topics = ResearchService.Topics.Select(t => new { id = t.Key, label = t.Value }),
    catalog.Data.SourceAuditDate, catalog.Data.UpdatedOn, catalog.Data.CoverageGaps,
    rankingMeaning = "Relevance to your research need, not a fire-danger score."
}));
app.MapGet("/api/investigations", (string? topic, string? fuelFamily, string? q, string? material, string? variable,
    ResearchService research, ICatalogRepository catalog) =>
{
    topic ??= "all";
    if (!ResearchService.ValidTopic(topic) || (fuelFamily is not null and not ("" or "solid" or "droplet" or "gas_jet"))
        || new[] { q, material, variable }.Any(s => s?.Length > 120))
        return Results.BadRequest(new { error = "Invalid topic, fuel family, or search value (maximum 120 characters)." });
    var rows = research.Rank(topic, fuelFamily ?? "", q ?? "", material ?? "", variable ?? "");
    return Results.Ok(new { investigations = rows, total = rows.Length, totalCatalog = catalog.Data.Investigations.Length,
        sourceAuditDate = catalog.Data.SourceAuditDate, coverageGaps = catalog.Data.CoverageGaps });
});
app.MapGet("/api/investigations/{id}", (string id, ICatalogRepository catalog) =>
    catalog.Find(id) is { } study ? Results.Ok(study) : Results.NotFound(new { error = "Investigation not found." }));
app.MapGet("/api/experiments/flex", (ICatalogRepository catalog) => Results.Ok(new
{
    records = catalog.FlexSample,
    scope = "12 source-checked transcriptions. Descriptive only; unresolved conditions prevent controlled comparisons."
}));
app.MapPost("/api/compare", (SelectionRequest request, ResearchService research) =>
{
    try { return Results.Ok(research.Compare(research.Select(request), request.ResearchTopic ?? "all")); }
    catch (ArgumentException error) { return Results.BadRequest(new { error = error.Message }); }
});
app.MapPost("/api/explain", async (SelectionRequest request, ResearchService research,
    ExplanationService explanation, CancellationToken cancellationToken) =>
{
    try { return Results.Ok(await explanation.Explain(research.Select(request), request.ResearchTopic ?? "all", cancellationToken)); }
    catch (ArgumentException error) { return Results.BadRequest(new { error = error.Message }); }
}).RequireRateLimiting("explanations");
app.MapPost("/api/ask", async (QuestionRequest request, ICatalogRepository catalog,
    ExplanationService explanation, CancellationToken cancellationToken) =>
{
    if (string.IsNullOrWhiteSpace(request.Question) || request.Question.Trim().Length < 8 || request.Question.Length > 1000
        || (request.InvestigationIds is { } ids && (ids.Length > 3 || ids.Any(id => catalog.Find(id) is null) || ids.Distinct().Count() != ids.Length)))
        return Results.BadRequest(new { error = "Enter a question of 8–1000 characters and up to three known study IDs." });
    return Results.Ok(await explanation.Ask(request.Question.Trim(), request.InvestigationIds ?? [], cancellationToken));
}).RequireRateLimiting("explanations");
// Static Flutter release files may be placed in wwwroot for one-origin hosting.
app.MapFallback((HttpContext context) =>
{
    if (context.Request.Path.StartsWithSegments("/api")) return Results.NotFound(new { error = "API route not found." });
    var index = Path.Combine(app.Environment.WebRootPath ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot"), "index.html");
    return File.Exists(index) ? Results.File(index, "text/html") : Results.NotFound();
});
app.Run();
