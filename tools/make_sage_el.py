# Sage vom Ritter am Ländtor: Erzählerstimme (ElevenLabs, Lorenz Beck), dann 7 echte Glockenschläge und Hufe
# (ElevenLabs Sound Effects). Aufruf: python3 tools/make_sage_el.py <stimme.mp3> <glocke.mp3> <hufe.mp3>
import subprocess, sys, numpy as np, wave
SR=44100; N=7; STEP=2.6
def load(f, ss=0.0):
    raw=subprocess.run(["ffmpeg","-loglevel","error","-ss",str(ss),"-i",f,"-ac","1","-ar",str(SR),"-f","s16le","-"],capture_output=True,check=True).stdout
    return np.frombuffer(raw,np.int16).astype(float)/32768
voice, bell, hoof = load(sys.argv[1]), load(sys.argv[2], 0.3), load(sys.argv[3])
norm=lambda x,p: x/np.max(np.abs(x))*p
voice=norm(voice,.9); bell=norm(bell,.75); hoof=norm(hoof,.6)
b0=len(voice)+int(SR*1.2)
total=b0+int(SR*(STEP*(N-1)))+len(bell)
h0=b0+int(SR*(STEP*(N-1)+1.4))
total=max(total,h0+len(hoof))+int(SR*.5)
a=np.zeros(total); a[:len(voice)]+=voice
fade=np.ones(len(bell)); cut=int(SR*STEP*1.6); fade[cut:]=0; fade[int(SR*STEP*1.1):cut]=np.linspace(1,0,cut-int(SR*STEP*1.1))
for i in range(N):
    k=b0+int(SR*STEP*i); env=np.ones(len(bell)) if i==N-1 else fade
    a[k:k+len(bell)]+=bell*env
a[h0:h0+len(hoof)]+=hoof
wind=np.convolve(np.random.default_rng(7).standard_normal(total),np.ones(800)/800,mode="same")*.12
a=a+wind; a=norm(a,.9)
with wave.open("tools/tmp/sage.wav","wb") as o: o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes((a*32767).astype(np.int16).tobytes())
subprocess.run(["ffmpeg","-y","-loglevel","error","-i","tools/tmp/sage.wav","-b:a","64k","src/audio/SAGE_LAENDTOR.mp3"],check=True)
print("ok", round(total/SR,1), "s")
