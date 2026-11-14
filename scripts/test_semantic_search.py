"""Small regression set for real local MiniLM retrieval; requires the running API, no Gemini calls."""
import argparse
import json
import urllib.parse
import urllib.request

CASES = [
    ('what is FOMA?', {'FLEX'}, 9),
    ('How does smoke particle size change as it ages in microgravity?', {'SAME', 'SAME-R'}, None),
    ('What materials and conditions were used in SAME-R?', {'SAME-R'}, None),
    ('What happens if the equipment used to dispense liquid is dirty?', {'FLEX'}, 22),
    ('How does a burning drop go out?', {'FLEX'}, None),
    ('Does moving air make a gas jet produce more soot?', {'SPICE'}, None),
    ('What happens when plastic catches alight in weightlessness?', {'BASS', 'BASS-II'}, None),
    ('putting out a fire', {'BASS', 'BASS-II', 'FLEX'}, None),
    ('extinguish flames', {'FLEX', 'BASS-II'}, None),
    ('flammablity of plastcs', {'BASS', 'BASS-II'}, None),
    ('What time is dinner?', set(), None),
    ('Who won the football game yesterday?', set(), None),
    ('zzxxyy qqqvvv', set(), None),
]

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base-url', default='http://127.0.0.1:5050')
    args=parser.parse_args()
    results=[]
    for query,expected,page in CASES:
        uri=args.base_url.rstrip('/')+'/api/investigations?'+urllib.parse.urlencode({'q':query})
        with urllib.request.urlopen(uri,timeout=60) as response: data=json.load(response)
        assert data['retrieval']['mode']=='hybrid', data['retrieval']
        rows=data['investigations']
        if not expected: assert not rows, (query, [r['study']['shortName'] for r in rows])
        else:
            assert rows and rows[0]['study']['shortName'] in expected, (query,[r['study']['shortName'] for r in rows])
            if page: assert rows[0]['matches'][0]['pdfPage']==page,(query,rows[0]['matches'][0])
            assert all('References' not in e.get('location','') for e in rows[0]['matches'])
        results.append({'query':query,'topStudy':rows[0]['study']['shortName'] if rows else None})
    print(json.dumps({'status':'passed','cases':results,'geminiCalled':False},indent=2))
if __name__=='__main__':main()
