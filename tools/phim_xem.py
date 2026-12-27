"""phim_xem.py ra canh1 canh2 .. : ghep cac khung thu thanh bang xem"""
import sys,os,glob
from PIL import Image
S=os.environ['SP']; F=[]
for c in sys.argv[2:]: F+=sorted(glob.glob(f'{S}/ph_{c}_?.jpg'))
W=int(os.environ.get('COT','3')); w=int(os.environ.get('RONG','640')); h=w*9//16; a=Image.new('RGB',(w*W,h*((len(F)+W-1)//W)))
for i,p in enumerate(F): a.paste(Image.open(p).resize((w,h)),(i%W*w,i//W*h))
a.save(f'{S}/{sys.argv[1]}.jpg',quality=90)
