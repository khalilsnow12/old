function [gbest,gbestval,convergence]= PSO_func(fhd,dim,N,T,lb,ub,varargin)
%[gbest,gbestval,fitcount]= PSO_func('f8',3500,200000,30,30,-5.12,5.12)
rand('state',sum(100*clock));
me=T;
ps=N;
D=dim;
cc=[2 2];   %acceleration constants
iwt=0.9-(1:me).*(0.5./me);
% iwt=0.5.*ones(1,me);
if length(lb)==1
    lb=repmat(lb,1,D);
    ub=repmat(ub,1,D);
end
mv=0.5*(ub-lb);
lb=repmat(lb,ps,1);
ub=repmat(ub,ps,1);
Vmin=repmat(-mv,ps,1);
Vmax=-Vmin;
pos=lb+(ub-lb).*rand(ps,D);

e=feval(fhd,pos',varargin{:});

fitcount=ps;
vel=Vmin+2.*Vmax.*rand(ps,D);%initialize the velocity of the particles
pbest=pos;
pbestval=e; %initialize the pbest and the pbest's fitness value
[gbestval,gbestid]=min(pbestval);
gbest=pbest(gbestid,:);%initialize the gbest and the gbest's fitness value
gbestrep=repmat(gbest,ps,1);
convergence=zeros(1,T);
convergence(1)=gbestval;
for i=2:me

        aa=cc(1).*rand(ps,D).*(pbest-pos)+cc(2).*rand(ps,D).*(gbestrep-pos);
        vel=iwt(i).*vel+aa;
        vel=(vel>Vmax).*Vmax+(vel<=Vmax).*vel;
        vel=(vel<Vmin).*Vmin+(vel>=Vmin).*vel;
        pos=pos+vel;
        pos=((pos>=lb)&(pos<=ub)).*pos...
            +(pos<lb).*(lb+0.25.*(ub-lb).*rand(ps,D))+(pos>ub).*(ub-0.25.*(ub-lb).*rand(ps,D));
        e=feval(fhd,pos',varargin{:});
        fitcount=fitcount+ps;
        tmp=(pbestval<e);
        temp=repmat(tmp',1,D);
        pbest=temp.*pbest+(1-temp).*pos;
        pbestval=tmp.*pbestval+(1-tmp).*e;%update the pbest
        [gbestval,tmp]=min(pbestval);
        convergence(i)=gbestval;
        gbest=pbest(tmp,:);
        gbestrep=repmat(gbest,ps,1);%update the gbest
    end
end


