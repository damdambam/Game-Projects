"""소스를 src-bundle.json 하나로 묶는다 / 되살린다.
사용: python3 bundle_source.py pack <app폴더> <PROGRESS.md> <출력.json>
      python3 bundle_source.py unpack <src-bundle.json> <대상폴더>
글꼴(.ttf)은 넣지 않는다: restore 후 tools/get_font.sh 로 다시 받는다."""
import json, os, sys

SKIP_DIRS = {'build', '.gradle', '.dart_tool', '.idea', 'ios', 'macos', 'linux', 'windows', '.git'}
TEXT_EXT = {'.dart', '.yaml', '.md', '.json', '.html', '.js', '.txt', '.xml', '.gradle', '.kts', '.properties', '.py', '.sh', '.lock', '.kt'}

def pack(app, progress, out):
    files = []
    root = os.path.dirname(os.path.abspath(app))
    for base in (app, os.path.join(root, 'tools')):
        for d, dirs, fs in os.walk(base):
            dirs[:] = [x for x in dirs if x not in SKIP_DIRS]
            for f in fs:
                p = os.path.join(d, f)
                if os.path.splitext(f)[1] not in TEXT_EXT or os.path.getsize(p) > 300_000:
                    continue
                files.append({'path': os.path.relpath(p, root), 'content': open(p, encoding='utf-8').read()})
    files.append({'path': 'PROGRESS.md', 'content': open(progress, encoding='utf-8').read()})
    json.dump(files, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
    print(len(files), 'files')

def unpack(src, dest):
    for f in json.load(open(src, encoding='utf-8')):
        p = os.path.normpath(os.path.join(dest, f['path']))
        if not p.startswith(os.path.abspath(dest)):
            continue
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w', encoding='utf-8').write(f['content'])

if __name__ == '__main__':
    {'pack': pack, 'unpack': unpack}[sys.argv[1]](*sys.argv[2:])
