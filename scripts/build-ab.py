"""Build the isolated Studio place with just the repository's fitted Rusthand."""
import hashlib
import json
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
out = root / 'test-places/MagneticCoreAB.rbxlx'
project = root / 'ab.project.json'
code = root / 'build/AB-Code.rbxlx'
subprocess.run(['rojo', 'build', project, '-o', code], check=True, cwd=root)
place = ET.parse(code)
scene = ET.parse(root / 'build/GravityFoundryV2.rbxlx')
model = scene.find(".//Item/Properties/string[@name='Name'][.='RusthandV2']/../..")
assert model is not None and len(model.findall(".//Item[@class='MeshPart']")) == 32
folder = ET.SubElement(place.find("./Item[@class='ReplicatedStorage']"), 'Item',
                       {'class':'Folder','referent':'RBX000000000000000000000000000000AB'})
ET.SubElement(ET.SubElement(folder,'Properties'),'string',name='Name').text='GravityFoundryArt'
folder.append(model)
keys = {i.text for i in model.iter('SharedString')}
strings = ET.SubElement(place.getroot(),'SharedStrings')
for entry in scene.findall('./SharedStrings/SharedString'):
    if entry.get('md5') in keys:
        strings.append(entry)
assert len(strings) == len(keys)
place.write(out, encoding='utf-8')
built = ET.parse(out)
ids = [item.get('referent') for item in built.iter('Item')]
assert len(ids) == len(set(ids))
assert all(ref.text in ids or ref.text == 'null' for ref in built.iter('Ref'))

def sources(tree):
    for name, node in tree.items():
        if isinstance(node, dict):
            if '$path' in node:
                yield name, (root / node['$path']).read_text()
            else:
                yield from sources(node)

expected = sorted(sources(json.loads(project.read_text())['tree']))
actual = sorted((i.findtext("Properties/string[@name='Name']"),
                 i.findtext("Properties/*[@name='Source']"))
                for i in built.iter('Item') if i.get('class') in ('Script','LocalScript','ModuleScript'))
assert actual == expected, 'packaged source mismatch'
print(f'{len(actual)} scripts verified, {len(keys)} shared strings, SHA256 {hashlib.sha256(out.read_bytes()).hexdigest()}')
