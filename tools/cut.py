"""cut.py sheet N.. : bang xem nhanh | cut.py final : ghep trailer + nhac"""
import sys,re,subprocess,os
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../trailer/raw/'); ORDER=[1,2,3,4,5,6,7,8,9,10,11]
def segs(n): return [(int(a),int(b)) for a,b in re.findall(r'SEG\s+(\d+)\s+(\d+)',open(R+f's{n}.log',errors='replace').read())]
def ff(*a): subprocess.run(['ffmpeg','-y','-loglevel','error',*a],check=True)
if sys.argv[1]=='sheet':
    out=sys.argv[2]; fr=[]
    for n in map(int,sys.argv[3:]):
        for a,l in segs(n):
            k=max(2,round(l/30/1.2)) if len(sys.argv)<6 else max(2,round(l/30/2.4))
            for i in range(k): f=a+int(l*(i+.5)/k); p=f'{out}_{len(fr):03d}.jpg'; ff('-ss',f'{f/30:.3f}','-i',R+f's{n}.avi','-frames:v','1','-vf','scale=640:-1',p); fr.append(p)
    from PIL import Image
    W=3; im=Image.new('RGB',(640*W,360*((len(fr)+W-1)//W)))
    for i,p in enumerate(fr): im.paste(Image.open(p),((i%W)*640,(i//W)*360)); os.remove(p)
    im.save(out+'.jpg',quality=88); print(len(fr),'khung')
else:
    P=[]; t=0
    for n in ORDER:
        for j,(a,l) in enumerate(segs(n)):
            if (n,j)==(4,1): l=72
            p=R+f'c{n}_{j}.mkv'; d=l/30; ff('-ss',f'{a/30:.4f}','-i',R+f's{n}.avi','-t',f'{d:.4f}','-af',f'aresample=48000,afade=t=in:d=0.03,afade=t=out:st={d-.05:.3f}:d=0.05,apad,atrim=0:{d:.4f}',*(['-vf','format=yuv420p,drawbox=x=0:y=983:w=1920:h=97:color=black:t=97'] if n in (1,2,6,7,9) else []),'-c:v','libx264','-crf','14','-preset','veryfast','-pix_fmt','yuv420p','-c:a','pcm_s16le','-ac','2',p); P.append(p); print(f'{t:6.2f}s canh {n}.{j} dai {d}'); t+=d
    open(R+'list.txt','w').write(''.join(f"file '{os.path.basename(p)}'\n" for p in P)); print('tong',t)
    import numpy as np, wave # tu tron am: tieng tran danh de len nhac, nen dinh bang tanh
    ff('-f','concat','-safe','0','-i',R+'list.txt','-vn','-c:a','pcm_s16le','-ar','48000','-ac','2',R+'sfx.wav')
    def rd(p): w=wave.open(p); return np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)/32768
    N=int(t*48000); a,m=rd(R+'sfx.wav')[:N],rd(R+'music.wav')[:N]; a,m=[np.pad(x,((0,N-len(x)),(0,0))) for x in(a,m)]
    k=2400; e=np.sqrt(np.convolve((a**2).mean(1),np.ones(k)/k,'same')); duck=1/(1+2.2*np.clip(e-.10,0,1))
    y=a*float(os.environ.get('SFX','.75'))+m*duck[:,None]*float(os.environ.get('MUS','.80')); y=np.tanh(y*1.05)*.92
    w=wave.open(R+'mix.wav','wb'); w.setparams((2,2,48000,0,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
    for q in range(0,72,6): s=y[q*48000:(q+6)*48000]; print(q,'s: %.1f dB, dinh %.2f'%(20*np.log10(np.sqrt((s**2).mean())+1e-9),abs(s).max()))
    ff('-f','concat','-safe','0','-i',R+'list.txt','-i',R+'mix.wav','-map','0:v','-map','1:a','-c:v','libx264','-crf','18','-preset','veryfast','-pix_fmt','yuv420p','-c:a','aac','-strict','-2','-b:a','224k','-movflags','+faststart','-t',f'{t:.3f}',R+'../Vien-Dong-Bang-trailer.mp4')
