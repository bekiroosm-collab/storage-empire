"""Original procedural score, Foley and offline Turkish synthetic dialogue."""
import math, random, wave, array, json, pathlib, subprocess, shutil
root=pathlib.Path("assets/audio"); root.mkdir(parents=True,exist_ok=True)
R=22050; tau=2*math.pi; rng=random.Random(427)
def wav(name,seconds,fn,stereo=False):
    n=int(R*seconds); buf=array.array("h")
    for i in range(n):
        t=i/R
        v=fn(t,i,n)
        if not isinstance(v,tuple): v=(v,v) if stereo else (v,)
        buf.extend(int(max(-.98,min(.98,x))*32767) for x in v)
    with wave.open(str(root/(name+".wav")),"wb") as w:
        w.setnchannels(2 if stereo else 1); w.setsampwidth(2); w.setframerate(R); w.writeframes(buf.tobytes())
def osc(f,t): return math.sin(tau*f*t)
def env(t,d=.1): return min(1,t/.009)*math.exp(-t/d)
def tone(name,f,seconds,decay):
    wav(name,seconds,lambda t,i,n: (osc(f,t)*.20+osc(f*2.01,t)*.05)*env(t,decay))
tone("ui_hover",420,.12,.034);tone("ui_click",570,.16,.055);tone("bid",330,.35,.13)
wav("success",.95,lambda t,i,n: sum(osc(f,max(0,t-j*.12))*.14*env(t-j*.12,.19) for j,f in enumerate([261.63,329.63,392,523.25]) if t>=j*.12))
wav("cash",.65,lambda t,i,n: (osc(1046,t)*.14+osc(1568,t)*.12+osc(2093,t)*.06)*env(t,.12)+(rng.random()*2-1)*.07*env(t,.035))
wav("crate",.6,lambda t,i,n: ((rng.random()*2-1)*.22+osc(112,t)*.13)*env(t,.075)+((rng.random()*2-1)*.13)*env(t-.19,.1) if t>=.19 else ((rng.random()*2-1)*.22+osc(112,t)*.13)*env(t,.075))
wav("load",.45,lambda t,i,n: (osc(70,t)*.28+(rng.random()*2-1)*.11)*env(t,.09))
wav("door",1.4,lambda t,i,n: ((osc(63,t)+osc(126,t)*.3)*.12+(rng.random()*2-1)*.07)*min(1,t/.10,max(0,(1.4-t)/.18))+(osc(49,max(0,t-1.13))*.25*env(t-1.13,.08) if t>1.13 else 0))
for j in range(4):
    wav("step_"+str(j),.28,lambda t,i,n: (osc(78+j*9,t)*.19+(rng.random()*2-1)*.24)*env(t,.045)+ (osc(112,t)*.10*env(t-.09,.03) if t>.09 else 0))
wav("intro",2.1,lambda t,i,n:(osc(55,t)*.23+osc(82.41,t)*.12+osc(110,t)*.08)*min(1,t/.14)*math.exp(-t/1.0))
# 32 second seamless original D minor / cinematic industrial theme.
chords=[(73.416,110,146.832,174.614,220),(58.27,87.307,116.54,146.832,174.614),(65.406,98,130.813,164.814,196),(55,82.407,110,138.591,164.814)]
def music(t,i,n):
    c=int(t/8)%4; local=t%8; fade=min(1,local/1.3,(8-local)/1.3)
    pad=sum(osc(f,t)*.026+osc(f*1.003,t)*.011 for f in chords[c])*fade
    pulse=t%.5; bass=osc(chords[c][0],t)*.10*env(pulse,.21)
    arp=osc(chords[c][2+int(t/.5)%3]*2,t)*.055*env(pulse,.15)
    kick=osc(52,t)*.13*env(t%1,.085)
    fade_loop=min(1,t/.25,(32-t)/.25)
    return ((pad+bass+arp+kick)*fade_loop,(pad*.91+bass+arp*.74+kick)*fade_loop)
wav("menu_theme",32,music,True)
# Filtered industrial wind and distant traffic, seamless fade at boundary.
low=0; slow=0
def ambient(t,i,n):
    global low,slow
    low=.985*low+.015*(rng.random()*2-1)
    slow=.9995*slow+.0005*(rng.random()*2-1)
    f=min(1,t/1,(24-t)/1)
    motor=(osc(45,t)+osc(90,t)*.28)*(.012+.006*osc(.12,t))
    return ((low*.35+slow*.8+motor)*f,(low*.27+slow*.8+motor*.85)*f)
wav("town_ambient",24,ambient,True)
voice_lines={"welcome":"Kasabaya hoş geldin. Bugünün ihaleleri hazır.","auction_start":"İhale başladı. Tekliflerinizi alalım.","bid_counter":"Rakip yeni teklif verdi.","auction_win":"İhale sizin. Deponuz açılıyor.","delivery":"Yük teslim alındı. İyi çalışmalar.","customer_sale":"Mağazanızda yeni bir satış gerçekleşti.","new_day":"Yeni gün başladı. İhaleler hazır."}
people=json.loads(pathlib.Path("data/people.json").read_text())
for role,lines in people.items():
    for i,line in enumerate(lines): voice_lines[role+"_"+str(i)]=line
exe=shutil.which("espeak-ng") or shutil.which("espeak")
if not exe: raise SystemExit("Turkish speech generator missing")
for key,line in voice_lines.items():
    pitch=48 if key.startswith(("rival","worker")) else 61 if key.startswith(("customer","staff")) else 52
    subprocess.run([exe,"-v","tr","-s","145","-p",str(pitch),"-a","95","-w",str(root/("voice_"+key+".wav")),line],check=True)
print("AUDIO_READY",len(list(root.glob("*.wav"))),"VOICE_READY",len(voice_lines),flush=True)
