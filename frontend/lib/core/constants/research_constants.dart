const Map<String, String> researchTopics = {
  'all': 'All research',
  'material_flammability': 'Material flammability',
  'suppression': 'Fire suppression',
  'smoke_formation': 'Smoke formation',
  'detection': 'Fire detection',
};

String familyLabel(String family) => switch (family) {
  'solid' => 'Solid fuel',
  'droplet' => 'Liquid droplets',
  'gas_jet' => 'Gas diffusion flame',
  'heated_materials' => 'Overheated materials',
  _ => family,
};
