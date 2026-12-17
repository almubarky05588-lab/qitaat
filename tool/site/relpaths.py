import re, glob
R='/home/claude/ghp'
def fix(path, pre):
    s=open(path).read()
    s=re.sub(r'(href|src)="/(?!/)', lambda m: f'{m.group(1)}="{pre}', s)
    s=s.replace(f'href="{pre}"', f'href="{pre or "./"}"')
    open(path,'w').write(s)
fix(f'{R}/index.html','')
for p in ['terms','privacy','refund','support']: fix(f'{R}/{p}/index.html','../')
