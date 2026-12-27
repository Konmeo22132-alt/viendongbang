"""Kich ban trailer: thu tu canh, ban do, nhip. phim_kich.py map TEN -> bien CF | phim_kich.py dung [ten_ra] -> ghep phim, ten game, tron tieng"""
import sys,json,os,subprocess,wave
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../trailer/raw2/')
MAP=dict(b1=3,b2=9,b3=12,b4=14,b5=15,b6=18,d5=24,e1=21,e2=24)
# canh, bat dau trong canh, do dai (giay, boi cua .6), am luong tieng dong
CUT=[('a1',0,4.8,.7),('a2',0,4.8,.7),('a3',0,2.4,.7),('a4',0,2.4,1.0),('a5',0,2.4,1.0),(None,0,1.2,0),
 ('b1',0,4.8,1),('b2',0,4.8,.9),('b3',0,2.4,.9),('b4',0,2.4,1),('b5',0,2.4,.9),('b6',0,4.8,1),('c1',0,7.2,.8),
 ('d8',0,1.8,.9),('d1',.2,1.2,1),('d2',.3,1.2,.9),('d7',0,1.8,1),('d5',0,1.8,.9),('d6',.3,1.8,.8),('d3',0,2.4,.7),('d4',.25,2.15,1),(None,0,.25,0),
 ('e1',0,6.0,1),('e2',0,6.0,.6),('e3',0,7.2,.6)]
MAU=dict(a='lutyuv=y=(val-126)*1.18+112:u=(val-128)*0.9+130:v=(val-128)*0.84+126,drawbox=y=0:h=138:c=black:t=138,drawbox=y=942:h=138:c=black:t=138') # chinh mau phan mo dau: lanh va dam hon
def cf(c):
    m=MAP.get(c); return json.dumps({"mode":"skirmish","diff":1,"map":"bang"} if m is None else {"mode":"mission","id":m})
def ff(*a): subprocess.run(['ffmpeg','-y','-v','error',*a],check=True)
def ten(p,d,t0=1.2): # chu ten game: loe sang roi nguoi dan, gian chu cham
    import numpy as np
    from PIL import Image,ImageDraw,ImageFont,ImageFilter
    W,H=1920,420; S='VIỄN ĐÔNG BĂNG'; F=ImageFont.truetype('C:/Windows/Fonts/bahnschrift.ttf',150); F.set_variation_by_axes([600,88]); n=int((d-t0)*60)
    w=[F.getlength(c) for c in S]; big=Image.new('L',(W*2,H*2)); G=ImageFont.truetype('C:/Windows/Fonts/bahnschrift.ttf',300); G.set_variation_by_axes([600,88])
    pr=subprocess.Popen(['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgba','-s',f'{W}x{H}','-r','60','-i','-','-c:v','png',p],stdin=subprocess.PIPE)
    rng=np.random.default_rng(3); gx=np.linspace(0,1,W)[None,:]; mask=None
    for i in range(n):
        t=i/60; tr=20+5.5*t
        if i%2==0 or mask is None:
            m=Image.new('L',(W*2,H*2)); D=ImageDraw.Draw(m); x=W-(sum(w)+tr*(len(S)-1)); 
            for c,k in zip(S,w): D.text((x,H-190),c,font=G,fill=255); x+=2*(k+tr)
            m=m.resize((W,H),Image.LANCZOS); mask=np.asarray(m,float)/255; q=m.resize((W//4,H//4)); gl=np.asarray(q.filter(ImageFilter.GaussianBlur(9)).resize((W,H)),float)/255; gs=np.asarray(q.filter(ImageFilter.GaussianBlur(3)).resize((W,H)),float)/255
        h=np.exp(-t*1.5); a=np.clip(t/.05,0,1)*np.clip((d-t0-t-.2)/1.3,0,1); sw=np.exp(-((gx-(t*.42-.25))/.05)**2)*.55
        ice=np.array([.90,.94,1.0]); hot=np.array([1.0,.62,.25]); col=(ice*(1-h)+hot*h)[None,None,:]*(1+.0*gx[...,None]); L=mask[...,None]*np.clip(col*(.93+sw[...,None])+h*.35,0,1)
        g=(gl*(.35+1.5*h)+gs*(.25+.7*h))[...,None]*(np.array([.35,.55,1.0])*(1-h)+hot*h); rgb=L+g*(1-mask[...,None]); al=np.clip(np.maximum(mask,rgb.max(2)),0,1)*a
        rgb=np.clip(rgb/np.maximum(np.maximum(mask,rgb.max(2)),1e-3)[...,None],0,1); pr.stdin.write((np.dstack([rgb,al])*255).astype('uint8').tobytes())
    pr.stdin.close(); pr.wait()
def dung(out):
    import numpy as np
    if not os.path.exists(R+'ten.mov') or os.environ.get('TEN'): ten(R+'ten.mov',7.2)
    P=[]; t=0; A=[]
    for i,(c,s,d,g) in enumerate(CUT):
        n=round(d*60); q=R+f'cat{i:02d}.mkv'; L=n/60; P.append(q)
        if c is None: os.path.exists(q) or ff('-f','lavfi','-i',f'color=black:s=1920x1080:r=60','-frames:v',str(n),'-c:v','libx264','-crf','12','-preset','ultrafast','-pix_fmt','yuv420p',q); A.append(np.zeros((int(round(L*48000)),2)))
        else:
            v=['-filter_complex','[1:v]setpts=PTS+1.2/TB[t];[0:v][t]overlay=0:330,format=yuv420p[v]','-map','[v]'] if c=='e3' else ['-map','0:v']+(['-vf',MAU[c[0]]] if c[0] in MAU else [])
            if not os.path.exists(q) or os.path.getsize(q)<1000 or os.path.getmtime(q)<os.path.getmtime(R+c+'.mkv') or os.environ.get('LAI'): ff('-ss',f'{s:.4f}','-i',R+c+'.mkv',*(['-i',R+'ten.mov'] if c=='e3' else []),*v,'-an','-frames:v',str(n),'-r','60','-c:v','libx264','-crf','12','-preset','ultrafast','-pix_fmt','yuv420p',q)
            ff('-ss',f'{s:.4f}','-i',R+c+'.mkv','-vn','-ar','48000','-ac','2','-c:a','pcm_s16le',R+'x.wav'); w=wave.open(R+'x.wav'); a=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)/32768; w.close(); m=int(round(L*48000)); a=np.pad(a[:m],((0,max(0,m-len(a))),(0,0)))
            e=np.minimum(1,np.minimum(np.arange(m)/480,(m-np.arange(m))/2400)); a=a*e[:,None]; rm=np.sqrt((a**2).mean())+1e-6; to={'a1':.02,'a2':.03,'a3':.03,'e2':.035,'e3':.015,'c1':.11}.get(c,.17)*g; a=a*min(9,to/rm); A.append(np.tanh(a*1.1)/1.1) # can bang tung canh, nen dinh
        print(f'{t:6.2f} {c} {d}'); t+=L
    open(R+'ds.txt','w').write(''.join(f"file '{os.path.basename(p)}'\n" for p in P))
    x=np.concatenate(A); w=wave.open(R+'nhac.wav'); m=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)/32768; w.close(); N=min(len(x),len(m)); x,m=x[:N],m[:N]
    k=4800; e=np.sqrt(np.convolve((x**2).mean(1),np.ones(k)/k,'same')); y=x*float(os.environ.get('SFX','1.0'))+m*(1/(1+1.1*np.clip(e-.12,0,1)))[:,None]*float(os.environ.get('MUS','.72')); y=np.tanh(y*1.1); y*=.95/np.abs(y).max()
    w=wave.open(R+'tron.wav','wb'); w.setparams((2,2,48000,0,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
    for q in range(0,int(t),6): f=lambda z:20*np.log10(np.sqrt((z[q*48000:(q+6)*48000]**2).mean())+1e-9); print(q,'tieng %.0f nhac %.0f tron %.0f dB'%(f(x),f(m),f(y)))
    if not os.path.exists(R+'hinh.mp4') or any(os.path.getmtime(q)>os.path.getmtime(R+'hinh.mp4') for q in P): ff('-f','concat','-safe','0','-i',R+'ds.txt','-an','-c:v','libx264','-crf','20','-preset','fast','-pix_fmt','yuv420p',R+'hinh.mp4')
    ff('-i',R+'hinh.mp4','-i',R+'tron.wav','-map','0:v','-map','1:a','-c:v','copy','-c:a','aac','-strict','-2','-b:a','256k','-movflags','+faststart',R+'../'+out); print('tong',t)
if __name__=='__main__':
    if sys.argv[1]=='map': print(cf(sys.argv[2]))
    else: dung(sys.argv[2] if len(sys.argv)>2 else 'Vien-Dong-Bang-trailer-dien-anh.mp4')
