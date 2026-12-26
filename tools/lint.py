# do bay "else/elif o dong sau bam vao if viet cung dong truoc"
import re,glob,sys
bad=0
for f in sorted(glob.glob('project/scripts/*.gd')):
    L=open(f,encoding='utf8').read().split('\n')
    for i,l in enumerate(L):
        m=re.match(r'(\t*)(else:|elif )',l)
        if not m: continue
        j=i-1
        while j>=0 and (not L[j].strip() or len(L[j])-len(L[j].lstrip('\t'))>len(m[1])): j-=1
        p=re.sub(r'"(\\.|[^"\\])*"','""',L[j]).strip(); p=re.sub(r'#.*','',p)
        q=re.match(r'(if|elif|for|while)\b',p)
        if q and re.search(r':\s*(?:.*;\s*)?(if|for|while)\b[^;]*:',p[2:]): bad+=1; print(f"{f}:{j+1}: {p[:230]}\n      {i+1}: {l.strip()[:80]}")
sys.exit(1 if bad else 0)
