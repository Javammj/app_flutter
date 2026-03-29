import pathlib

def strip_comments(code):
    i = 0
    n = len(code)
    out = []
    in_string = False
    string_delim = ''
    triple = False
    raw = False
    while i < n:
        c = code[i]
        if in_string:
            out.append(c)
            if c == '\\':
                if not raw and i + 1 < n:
                    out.append(code[i+1])
                    i += 1
            elif triple:
                if code[i:i+3] == string_delim:
                    out.append(code[i+1:i+3])
                    i += 2
                    in_string = False
            elif c == string_delim:
                in_string = False
            i += 1
            continue
        if code[i:i+2] == '//':
            i += 2
            while i < n and code[i] != '\n':
                i += 1
            continue
        if code[i:i+2] == '/*':
            i += 2
            while i < n and code[i:i+2] != '*/':
                i += 1
            i += 2
            continue
        if c in "'\"":
            raw = (i > 0 and code[i-1] in 'rR')
            if code[i:i+3] == c*3:
                string_delim = c*3
                triple = True
                in_string = True
                out.append(string_delim)
                i += 3
                continue
            else:
                string_delim = c
                triple = False
                in_string = True
                out.append(c)
                i += 1
                continue
        out.append(c)
        i += 1
    return ''.join(out)

root = pathlib.Path('lib')
for path in root.rglob('*.dart'):
    text = path.read_text(encoding='utf-8')
    new_text = strip_comments(text)
    if new_text != text:
        path.write_text(new_text, encoding='utf-8')
        print('cleaned', path)
print('done')
