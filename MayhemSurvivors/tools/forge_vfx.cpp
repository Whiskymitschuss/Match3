// Offline flipbook baker. Build with g++ -O3 -std=c++17 forge_vfx.cpp -l:libwebp.so.7 -o forge_vfx
// Run from assets/vfx/forge. Four columns, four rows, two beats per area sheet.
#include <cstdint>
#include <vector>
#include <cmath>
#include <cstdio>
#include <algorithm>
extern "C" size_t WebPEncodeRGBA(const unsigned char*,int,int,int,float,unsigned char**);
extern "C" void WebPFree(void*);
using namespace std;
using F=float;
constexpr F PI=3.14159265f;
F sat(F x){return clamp(x,0.f,1.f);}
F sq(F x){return x*x;}
F bell(F x){return expf(-x*x);}
F smooth(F a,F b,F x){x=sat((x-a)/(b-a));return x*x*(3-2*x);}
F rnd(uint32_t n){n^=n>>16;n*=0x7feb352d;n^=n>>15;n*=0x846ca68b;n^=n>>16;return (n&65535)/65535.f;}
F mix(F a,F b,F t){return a+(b-a)*t;}
F noise(F x,F y){
 int i=floorf(x),j=floorf(y);uint32_t k=i+j*4253;
 F a=smooth(0,1,x-i),b=smooth(0,1,y-j);
 return mix(mix(rnd(k),rnd(k+1),a),mix(rnd(k+4253),rnd(k+4254),a),b)-.5f;
}
F turbulence(F x,F y){return noise(x,y)+.52f*noise(2.1f*x+11,2*y)+.25f*noise(5*x,5*y+43)+.13f*noise(10*x,10*y);}
struct Color {
 F r,g,b;
 Color(int hex):r((hex>>16)/255.f),g(((hex>>8)&255)/255.f),b((hex&255)/255.f){}
 Color(F a,F b,F c):r(a),g(b),b(c){}
 Color operator*(F f)const{return {r*f,g*f,b*f};}
 Color operator+(Color c)const{return {r+c.r,g+c.g,b+c.b};}
};
struct Palette {Color dark,low,mid,fire,core;};
const Palette ramp[]={
 {0x190b29,0x852042,0xff3a0d,0xffad23,0xfff9bc},
 {0x190c31,0x471184,0xa321fd,0xff56ef,0xffedff},
 {0x081f28,0x00614c,0x2ccc3b,0xc0fc1a,0xffffbf},
 {0x12163c,0x2942bb,0x108fff,0x67faff,0xf6ffff},
 {0x100d3d,0x4e1dae,0x305bfa,0x21e7ff,0xfffffd},
 {0x092044,0x005398,0x039cb4,0x3affed,0xeaffff}
};
struct Pixel{
 Color col=0; F a=0;
 void over(Color c,F t){t=sat(t);col=c*t+col*(1-t);a+=t*(1-a);}
 void glow(const Palette& p,F g,F m=1){
  if(g<=.001f)return;
  over(p.mid,sat(g*2.6f)*m);
  over(p.fire,sat((g-.25f)*2.1f)*m);
  over(p.core,sat((g-.63f)*2.6f)*m);
 }
};
// A forked crack is continuous in the radial direction; the branches end inside the rim.
F vein(F x,F y,F t,int count,F freq){
 F angle=atan2f(y,x)*count/(2*PI)+.5f;
 F r=hypotf(x,y),i=floorf(angle);
 F d=(angle-i-.5f)*2*PI/count;
 d+=freq*turbulence(9*r+t,i*3.1f+t);
 F split=abs(d-.3f*(r-.52f));
 F crop=smooth(.03,.25,r)*smooth(1,.7,r);
 return max(bell(d*(24+42*r)),.61f*bell(69*split)*smooth(.54f,.62f,r))*crop;
}
Pixel field(int kind,F x,F y,int frame){
 const auto& p=ramp[kind];
 bool live=frame>=8;
 F q=(frame%8)/7.f;
 F t=live?1+q:q;
 F a=atan2f(y,x),r=hypotf(x,y);
 F n=turbulence(x*6+31,y*6+12);
 F drift=turbulence(x*5-r*t*1.1f,y*5-2*t);
 F rip=sin(9*a+2*n-1.6f*t)+.64f*sin(21*a+3*drift+1.5f*t);
 F warp=n*.14f+drift*.068f+.039f*rip;
 if(kind==3)warp=.08f*n+.099f*abs(sin(6*a));
 if(kind==1)warp=.13f*noise(4*x-2*t,5*y)+.069f*sin(5*a+2.7f*r-3*t);
 F d=r+warp;
 F end=smooth(1.06f,.89f,d)*smooth(1.16f,1.05f,r);
 F flame=live?(.68f+.28f*bell((q-.17f)*3.1f)):(.37f+.32f*q);
 Pixel s;
 if(r>1.17f)return s;
 // Charred contact shadow and painted under-light.
 s.over(p.dark,smooth(1.14f,.91f,d)*(.51f+.12f*n));
 s.over(p.low,end*(flame+.38f*drift));
 F wave=abs(d-.94f);
 F cuts=sat(n*2+drift+.42f);
 s.glow(p,bell(wave*10)*.24f+bell(wave*37.f)*(.08f+cuts*.97f),.88f);
 F twist=a+(kind==1?4.7f:1.55f)*r-t*2.3f;
 F u=cosf(twist)*r,v=sinf(twist)*r;
 F swirl=turbulence(u*5+12,v*5+43);
 F take=live?smooth(.14f,.65f,q):1-q;
 F rush=bell((r-.16f-.70f*take+warp)*13);
 F energy=0;
 if(kind==0){
  F ridge=vein(x,y,0,9,.245f);
  F plate=abs(n+.18f*noise(x*32,y*32));
  s.over(p.dark,end*sat(.74f-plate)*.67f);
  energy=ridge*1.51f+smooth(.20f,.02f,plate)*smooth(.85f,.25f,r)*.54f+smooth(.75f,.15f,r)*.12f;
  energy+=live?smooth(1-q*.34f,.09f,d)*sat(1.1f+drift*2.1f):rush*sat(drift+.18f);
 }else if(kind==1){
  F tails=sin(5*twist-9*r+swirl*5);
  energy=sat(.75f+swirl)*powf(sat(.48f+.55f*tails),2)*.92f+max(0.f,swirl*.94f);
  energy+=bell((d-.34f)*22)*.86f+rush*.38f;
  s.over(p.dark,smooth(.40f,.25f,d));
  energy*=smooth(.2f,.34f,d);
  if(live)energy+=bell(r*2.5f)*(.38f+1.6f*(1-q));
 }else if(kind==2){
  F slime=turbulence(x*4.2f+t*.71f,6*y-t);
  F bubble=abs(slime-.14f);
  energy=.27f+.32f*slime+.6f*bell(bubble*32)+.33f*rush+.28f*swirl;
  if(slime>.22f)s.over(p.dark,.64f);
  if(live)energy+=.75f*smooth(.85f,.15f,r);
 }else if(kind==3){
  F b=abs(remainderf(a,PI/3));
  F blade=max(0.f,1-b*(r*22+1))+sat(1-abs(b*.5f+.63f*r-.43f)*48)*.8f;
  F crystal=vein(x,y,0,12,.06f);
  energy=.14f+.84f*blade+.63f*crystal+.30f*rush+floorf(n*8)*.04f;
  if(live)energy+=smooth(1.f,.24f,d)*.78f;
 }else if(kind==4){
  energy=vein(x,y,.72f*t,7,.35f)*1.8f+bell(r*2.7f)*.42f+.18f*rush;
  if(live)energy+=smooth(.68f,.05f,d);
 }else{
  F foam=abs(swirl+.07f+sin(7*twist)*.12f);
  energy=.16f+sat(.36f+swirl)*rush+.85f*bell(foam*16.f)+.38f*swirl;
 }
 s.glow(p,energy*flame*1.2f,end);
 // Fractured leading edge. The silhouettes extend beyond the footprint only as sparks.
 F rim=abs(d-.91f+.08f*swirl);
 s.glow(p,bell(rim*72)*(.12f+cuts)*flame);
 F tongues=sin(17*a+warp*5+2*r-t*2+2*drift);
 s.glow(p,smooth(.6f,1,tongues)*.9f*bell((d-.85f)*8)*sat(.42f+n));
 s.col=s.col*smooth(1.165f,1.08f,r);s.a*=smooth(1.165f,1.08f,r);
 if(live){
  F front=.2f+1.12f*sqrtf(q);
  s.glow(p,bell((d-front+.1f*drift)*10)*.84f*smooth(1.13f,.86f,r));
  s.glow(p,bell(r*2.f)*1.6f*(1-q)*(1.1f+drift));
 }
 return s;
}
Pixel streak(int kind,F x,F y,int f){
 const auto& p=ramp[kind];
 F t=(f%8)/8.f, u=x*.5f+.5f;
 F a=2*PI*(u*1.6f-t);
 F n=turbulence(6*x+sin(a),4*y+cos(a)),d=abs(y);
 F shape=d+.13f*n;
 F fade=smooth(0,.055f,u)*smooth(1,.958f,u);
 F crest=sin(3*a+4*y+2*n);
 F fork=abs(y-.4f*turbulence(14*x+sin(a),cos(a)*1.5f));
 Pixel s;
 s.over(p.dark,smooth(1.02f,.85f,shape)*.62f);
 s.over(p.low,smooth(1.f,.8f,shape)*.48f);
 F heat=bell((shape-.83f)*9)*(.45f+.31f*crest)+bell(shape*1.78f)*.33f;
 if(kind==4)heat+=1.36f*bell(21*fork)+.61f*bell(9*fork)+.62f*bell(27*(fork-.27f+n*.3f));
 else if(kind==2){
  F v=sin(a*1.4f);
  F vine=y-.32f*sin(a);
  heat+=bell(vine*6)*.6f+bell((vine-.1f)*27)*.9f+bell((y+.47f*v)*13)*.45f;
 }else heat+=.89f*bell((d*.58f+u*1.65f-t-roundf(d*.58f+u*1.65f-t)+n*.18f)*10)*smooth(1.f,.48f,d);
 heat+=smooth(.9f,.2f,shape)*n*.45f;
 s.glow(p,heat,smooth(1.07f,.88f,d));
 s.a*=fade;s.col=s.col*fade;
 return s;
}
// A head and tapering wake. Impact point is at 78% of the width.
Pixel bolt(int kind,F x,F y,int f){
 const auto& p=ramp[kind];
 F t=f/8.f,u=x*.5f+.5f;
 F a=2*PI*(u-t);
 F n=turbulence(7*x+sin(a),3*y+cos(a));
 F v=y+.25f*sin(a*2)*(1-u)+.28f*n;
 F b=(u-.778f)*4.9f;
 F r=hypotf(b,y*1.29f);
 if(kind==3)r=abs(b-.045f)+abs(y)*1.14f;
 if(kind==4)r=abs(b)+abs(y)*1.26f+n*.4f;
 if(kind==0 || kind==1)r+=.14f*n;
 F tail=bell(v/(.06f+u*.44f))*smooth(0,.75f,u)*smooth(.83f,.7f,u);
 Pixel s;
 s.over(p.dark,.97f*max(smooth(.94f,.7f,r),tail));
 s.glow(p,.75f*tail*sat(.78f+n*2)+.32f*bell(r*1.65f));
 s.glow(p,smooth(.72f,.06f,r)+.23f*bell((r-.54f)*19));
 s.over(p.core,.96f*bell((r-.61f)*33)*sat(y+1));
 s.over(0xffffff,smooth(.37f,.12f,r));
 return s;
}
int main(){
 const char* names[]={"magma","rift","toxin","cryo","volt","surf"};
 for(int mode=0;mode<3;mode++)for(int k=0;k<6;k++){
  int w=mode==0?192:mode==1?224:96,h=mode==0?192:mode==1?80:48;
  int width=w*4,height=h*(mode?2:4);
  vector<unsigned char> data(4*width*height);
  for(int f=0;f<(mode?8:16);f++)for(int j=0;j<h;j++)for(int i=0;i<w;i++){
   F x=2*(i+.5f)/w-1,y=2*(j+.5f)/h-1;
   auto s=mode==0?field(k,x*1.18f,y*1.18f,f):mode==1?streak(k,x,y,f):bolt(k,x,y,f);
   auto at=((j+h*(f/4))*width+i+w*(f%4))*4;
   auto z=s.a<.0005f?0:255/s.a;
   data[at]=min(255.f,s.col.r*z);data[at+1]=min(255.f,s.col.g*z);data[at+2]=min(255.f,s.col.b*z);data[at+3]=255*sat(s.a);
  }
  unsigned char* compressed=nullptr;size_t bytes=WebPEncodeRGBA(data.data(),width,height,width*4,89,&compressed);
  if(!bytes)return 1;
  char path[80];snprintf(path,sizeof path,"%s_%s.webp",names[k],mode==0?"ground":mode==1?"wake":"bolt");
  auto out=fopen(path,"wb");if(!out)return 1;fwrite(compressed,1,bytes,out);fclose(out);WebPFree(compressed);
 }
}
