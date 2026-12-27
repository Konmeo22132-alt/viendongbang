# sach_xem.py ra.jpg a b c : moi hang mot doan, 6 khung trai deu, de xem lai
import sys
from PIL import Image
W,H=416,234; L=sys.argv[2:]; o=Image.new('RGB',(W*5,H*len(L)))
for r,k in enumerate(L):
    m=Image.open(f'project/assets/sach/sach_{k}.webp')
    for c,i in enumerate([4,18,32,46,62]): x,y=i%8*W,i//8*H; o.paste(m.crop((x,y,x+W,y+H)),(c*W,r*H))
o.save(sys.argv[1],quality=85)
