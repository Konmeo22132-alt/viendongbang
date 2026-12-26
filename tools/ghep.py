import sys,os
from PIL import Image
S=os.environ['SP']; o=sys.argv[1]; n=sys.argv[2:]; a=Image.new('RGB',(1920,540*((len(n)+1)//2)))
for i,x in enumerate(n):
    p=f'{S}/{x}.png'
    if os.path.exists(p): a.paste(Image.open(p).convert('RGB').resize((960,540)),(i%2*960,i//2*540))
a.save(f'{S}/{o}.jpg',quality=88)
