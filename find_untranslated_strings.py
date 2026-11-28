import os
import re
root = 'lib/app/screens'
pattern = re.compile(r"\b(?:text|hintText|title|label|firstText|linkText)\s*:\s*(?:'[^']*'|\"[^\"]*\")")
ignore = re.compile(r"\.tr")
results = []
for dp, _, fns in os.walk(root):
    for fn in fns:
        if fn.endswith('.dart'):
            p = os.path.join(dp, fn)
            with open(p, encoding='utf-8') as fh:
                for i, line in enumerate(fh, 1):
                    if pattern.search(line) and not ignore.search(line):
                        text = line.strip()
                        if re.search(r"[A-Za-z]", text):
                            results.append(f"{p}:{i}:{text}")
print('\n'.join(results))
