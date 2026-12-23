// Original Selah motion artwork. CC0-1.0. Every time input is periodic over one loop.
#include <metal_stdlib>
using namespace metal;
struct Settings { uint width; uint height; uint family; uint level; float time; float duration; };
float hash(float2 p) { return fract(sin(dot(p,float2(127.1,311.7)))*43758.5453); }
float noise(float2 p) {
    float2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
    return mix(mix(hash(i),hash(i+float2(1,0)),f.x),mix(hash(i+float2(0,1)),hash(i+1),f.x),f.y);
}
float fbm(float2 p) {
    float result=0, weight=.5;
    for (int i=0;i<6;i++) { result+=weight*noise(p); p=float2(1.6*p.x-1.2*p.y,1.2*p.x+1.6*p.y)+3.1; weight*=.5; }
    return result;
}
float box2(float2 p,float2 b) { float2 q=abs(p)-b; return length(max(q,0.0))+min(max(q.x,q.y),0.0); }
float crossDistance(float2 p) { return min(box2(p,float2(.095,.5)),box2(p-float2(0,-.16),float2(.315,.09))); }
float2 turn(float2 p,float a) { return float2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y); }
float haze(float2 p,float phase,float speed) {
    float2 orbit=float2(cos(phase*speed),sin(phase*speed));
    float n=fbm(p*2.6+orbit*.5);
    return fbm(p*3.4+float2(n,n*.7)+orbit*.45);
}
float3 crosslight(float2 p,float phase,float level) {
    float reveal=(level-1.0)*.5;
    float2 q=p-float2(0,-.03);
    q=turn(q,.015*sin(phase));
    float dist=crossDistance(q);
    float h=haze(p,phase,1+floor(reveal*2));
    float softness=mix(.085,.006,reveal);
    float silhouette=1-smoothstep(-softness,softness,dist);
    float glow=exp(-max(0.0,dist)*mix(9.0,17.0,reveal));
    float edge=exp(-abs(dist)*mix(14.0,90.0,reveal));
    float breath=.86+.14*sin(phase+1.1);
    float3 color=float3(.018,.022,.032);
    color+=float3(.47,.29,.16)*glow*(.35+.65*reveal)*breath*(.55+.45*h);
    color=mix(color,float3(.018,.023,.032)*(1+.8*h),silhouette*.95);
    color+=float3(.54,.37,.22)*edge*(.08+.4*reveal)*breath;
    float angle=atan2(q.y+.17,q.x);
    float rays=pow(max(0.0,sin(angle*9+phase*2+fbm(p*3)*3)),10.0);
    color+=float3(.23,.16,.10)*rays*exp(-length(q)*2.0)*(.05+.35*reveal)*(1-silhouette);
    color+=float3(.095,.072,.052)*h*(.12+.24*reveal)*exp(-dot(p,p)*.8);
    return color;
}
float3 heavenward(float2 p,float phase,float level) {
    float strength=(level-1)*.5;
    float2 q=p-float2(.03,-.38);
    float r=length(q*float2(.85,1));
    float a=atan2(q.y,q.x);
    float cloudPhase=phase*(1+floor(strength*2));
    float2 orbit=float2(cos(cloudPhase),sin(cloudPhase));
    float warp=fbm(q*2.0+orbit*.25);
    float n=fbm(turn(q,.08*sin(phase))*4.7+float2(warp*1.4,warp)+orbit*.6);
    float ridges=.5+.5*sin(r*15.0+n*6.0+cloudPhase*2);
    float depth=fbm(q*8+float2(orbit.y,orbit.x)*.6);
    float clouds=smoothstep(.34-.07*strength,.84-.07*strength,n*.85+ridges*.24+depth*.13);
    float opening=smoothstep(.075,.28,r+n*.1);
    float rim=pow(max(0.0,1-abs(n-.55)*3),3.0)*(.4+.6*ridges);
    float glow=exp(-r*2.8);
    float rays=pow(max(0.0,sin(a*8+sin(phase)*.4+n*2)),8.0)*glow*smoothstep(.09,.23,r);
    float3 color=mix(float3(.025,.049,.079),float3(.065,.106,.145),glow);
    color+=float3(.17,.23,.27)*clouds*opening*(.5+.6*strength);
    color+=float3(.24,.18,.105)*rim*opening*glow*(.28+.55*strength);
    color+=float3(.34,.28,.18)*glow*(1-opening)*(.4+.8*strength);
    color+=float3(.14,.10,.05)*pow(glow,2.0)*(.2+.7*strength);
    color+=float3(.11,.15,.17)*rays*(.1+.7*strength)*(1-clouds*.65);
    return color;
}
float3 gatheringStorm(float2 p,float phase,float level) {
    float strength=(level-1)*.5;
    float2 orbit=float2(cos(phase*(1+floor(strength*2))),sin(phase*(1+floor(strength*2))));
    float warp=fbm(p*2+orbit*.4);
    float n=fbm(p*4+float2(warp*1.7,warp*.8)+orbit*.65);
    float fine=fbm(p*8.7+float2(orbit.y,orbit.x)*.5);
    float clouds=smoothstep(.23,.8,n*.85+fine*.23);
    float contour=pow(max(0.0,1-abs(n-.57)*4),2.0);
    float2 light=float2(.75*cos(phase),-.45+.1*sin(phase));
    float illumination=exp(-length((p-light)*float2(.75,1))*2.2);
    float pulse=.45+.55*pow(.5+.5*sin(phase*2-.8),4.0);
    float3 color=float3(.018,.026,.055);
    color+=float3(.11,.14,.22)*clouds*(.65+strength*.65);
    color+=float3(.19,.21,.27)*contour*illumination*(.16+strength*.8)*pulse;
    color+=float3(.05,.065,.11)*fine*strength;
    // Full adds branching, slowly illuminated filaments within the cloud bank.
    // Broad continuous pulses keep the effect a moving atmosphere rather than rapid flashes.
    float grid=p.x*35, cell=floor(grid), fraction=fract(grid);
    float jagged=mix(hash(float2(cell,7)),hash(float2(cell+1,7)),fraction)-.5;
    float line=p.y+.37+.13*sin(p.x*4+phase)+jagged*.12*(.7+.3*sin(phase));
    float fork=p.y+.58+.1*sin(p.x*6+phase)+jagged*.09;
    float filament=exp(-abs(line)*250)+.45*exp(-abs(fork)*300);
    float glow=exp(-abs(line)*25);
    color+=float3(.22,.23,.28)*(filament*.65+glow*.2)*strength*strength*pulse;
    return color;
}
float2 intersectBox(float3 ro,float3 rd,float3 center,float3 size) {
    float3 a=(center-size-ro)/rd,b=(center+size-ro)/rd;
    float3 lo=min(a,b),hi=max(a,b);
    return float2(max(max(lo.x,lo.y),lo.z),min(min(hi.x,hi.y),hi.z));
}
float3 stoneLight(float2 p,float phase,float level) {
    float strength=(level-1)*.5;
    float3 ro=float3(p.x*.82,-p.y*.82-0.04,-3);
    float3 rd=normalize(float3(p.x*.1,-p.y*.1,1));
    float angle=.32+(.07+.15*strength)*sin(phase),tilt=.18+(.02+.035*strength)*cos(phase);
    ro.xz=turn(ro.xz,angle); rd.xz=turn(rd.xz,angle);
    ro.yz=turn(ro.yz,tilt); rd.yz=turn(rd.yz,tilt);
    float2 vertical=intersectBox(ro,rd,float3(0),float3(.105,.59,.105));
    float2 horizontal=intersectBox(ro,rd,float3(0,.2,0),float3(.34,.09,.105));
    bool v=vertical.y>=max(vertical.x,0.0),h=horizontal.y>=max(horizontal.x,0.0);
    float mist=haze(p,phase,1);
    float3 color=float3(.017,.023,.032)+float3(.055,.065,.07)*mist*(.2+strength*.4);
    float floorGlow=exp(-pow(p.y-.79,2)*110.0-p.x*p.x*10);
    color+=float3(.055,.047,.035)*floorGlow;
    if (v||h) {
        bool useV=v&&(!h||vertical.x<horizontal.x);
        float hit=useV?vertical.x:horizontal.x;
        float3 pos=ro+hit*rd;
        float3 center=useV?float3(0):float3(0,.2,0);
        float3 size=useV?float3(.105,.59,.105):float3(.34,.09,.105);
        float3 distances=abs(abs(pos-center)-size);
        float3 normal=distances.x<distances.y&&distances.x<distances.z?float3(sign(pos.x-center.x),0,0):distances.y<distances.z?float3(0,sign(pos.y-center.y),0):float3(0,0,sign(pos.z-center.z));
        float3 light=normalize(float3(-.7+.6*cos(phase),.8+.15*sin(phase),-1));
        float diffuse=max(0.0,dot(normal,light));
        float stone=fbm(pos.xy*42+pos.z*4)*.7+fbm(pos.xy*160)*.3;
        float sweep=.5+.5*sin(pos.y*6+phase*2);
        float bevel=pow(max(0.0,1.0-min(distances.x,distances.y)*90),3.0);
        color=float3(.26,.28,.28)*(.43+stone*.8)*(.18+diffuse*(.42+.75*strength));
        color+=float3(.15,.115,.075)*sweep*diffuse*(.15+.38*strength);
        color+=float3(.025,.032,.035)*bevel;
    }
    return color;
}
kernel void render(texture2d<uint,access::write> output [[texture(0)]],constant Settings &s [[buffer(0)]],uint2 id [[thread_position_in_grid]]) {
    if(id.x>=s.width||id.y>=s.height)return;
    float2 uv=(float2(id)+.5)/float2(s.width,s.height);
    float2 p=(uv-.5)*float2(float(s.width)/float(s.height),1.0)*2;
    float phase=6.28318530718*s.time/s.duration;
    float3 color;
    if(s.family==0) color=crosslight(p,phase,float(s.level));
    else if(s.family==1) color=heavenward(p,phase,float(s.level));
    else if(s.family==2) color=gatheringStorm(p,phase,float(s.level));
    else color=stoneLight(p,phase,float(s.level));
    float vignette=1.0-.22*smoothstep(.4,1.9,length(p));
    color*=vignette;
    // Fixed fine dither avoids banding without adding flickering grain to projection.
    color+=(hash(float2(id))-.5)/255.0;
    // Warm-white text stays readable at every point in the loop, including Full.
    color=clamp(color,float3(0),float3(.42));
    output.write(uint4(uint3(color*255.0),255),id);
}
