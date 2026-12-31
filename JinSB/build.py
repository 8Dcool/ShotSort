"""Build a JinSB source from local package manifests, without modifying APT files."""
import hashlib
import json
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent
output = Path(sys.argv[1])
(output / 'packages').mkdir(parents=True, exist_ok=True)
source = json.loads((root / 'source.json').read_text())
source['packages'] = []
for path in sorted(root.glob('tweaks/*/package.json')):
    meta = json.loads(path.read_text())
    for key in ('id', 'version'):
        assert re.fullmatch(r'[a-zA-Z0-9._-]+', meta[key])
    entry = {k: v for k, v in meta.items() if k in ('id','name','version','author','description','section','app','only')}
    meta['script'] = path.with_name('tweak.js').read_text()
    data = json.dumps(meta, ensure_ascii=False, indent=1).encode()
    entry['file'] = f"packages/{meta['id']}-{meta['version']}.json"
    (output / entry['file']).write_bytes(data)
    entry['sha256'] = hashlib.sha256(data).hexdigest()
    source['packages'].append(entry)
assert source['packages']
(output / 'repo.json').write_text(json.dumps(source, ensure_ascii=False, indent=1))
