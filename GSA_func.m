function [con,gbest, gbestval] = GSA_func(fhd,N,T,para,lb,ub,dim,varargin)
format short e
% make copies of parameters

% T = param.NGen;        % Maximum Number of Iterations
% N = param.NP;            % Population Size
G0 = para.G0;            % GSA G0
alfa = para.alfa;        % GSA alfa
Rpower = para.Rpower;    % GSA power of 'R'
ElitistCheck = para.ElitistCheck; 

X = lb+(ub-lb).*rand(N,dim);
V = zeros(N, dim);

for j = 1:N
    fitness(j,1) = feval(fhd,X(j,:)',varargin{:});
end
[best , bestX]=min(fitness);                  % minimization
Fbest=best;
Xbest=X(bestX,:);
con = [];
con=[con; Fbest];

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for it=2:T
    [M] = massCalculation(fitness);  % Calculation of M
    G = G0*exp(-alfa*it/T);       % Calculation of Gravitational constant
    a = Gfield(M,X,G,Rpower,ElitistCheck,it,T); %Calculation of accelaration
    V=rand(N,dim).*V+a;
    X=X+V;
    for j = 1:N
        Tp=X(j,:)>ub;
        Tm=X(j,:)<lb;
        X(j,:)=(X(j,:).*(~(Tp+Tm)))+((rand(1,dim).*(ub-lb)+lb).*(Tp+Tm));  
        fitness(j,1) = feval(fhd,X(j,1:dim)',varargin{:});     
    end
    [best , bestX]=min(fitness);                  % minimization
    if best<Fbest  %minimization.
        Fbest=best;
        Xbest=X(bestX,:);
    end     
    con=[con;Fbest];
end    %iteration
gbest = Xbest;
gbestval = Fbest;

function [M] = massCalculation(fitness)
Fmax=max(fitness); Fmin=min(fitness); 
[N , ~]=size(fitness);
   if Fmax==Fmin
       M=ones(N,1);     
   else
      best=Fmin;worst=Fmax; 
      M=(fitness - worst)./(best - worst);
   end
M=M./sum(M);

function a = Gfield(M,X,G,Rpower,ElitistCheck,it,NGen)
 [N,dim]=size(X);
 final_per=2; %In the last iteration, only 2 percent of agents apply force to the others.

 if ElitistCheck==1
     kbest=final_per+(1-it/NGen)*(100-final_per); %kbest in eq. 21.
     kbest=round(N*kbest/100);
 else
     kbest=N; 
 end
 [~ , ds]=sort(M,'descend');
 for i=1:N
     E(i,:)=zeros(1,dim);
     for ii=1:kbest
         j=ds(ii);
         if j~=i
            R=norm(X(i,:)-X(j,:),2); %Euclidian distanse.
            for k=1:dim 
                E(i,k)=E(i,k)+rand*(M(j))*((X(j,k)-X(i,k))/(R^Rpower+eps)); %note that Mp(i)/Mi(i)=1              
            end
         end
     end
 end
a=E.*G; % acceleration ,note that Mp(i)/Mi(i)=1

% clc;clear all;close all
% % % ===================================================================== %
% % % A Gravitational Search Algorithm (demo)                               %
% % % ===================================================================== %
% % % Author: aoyuan                                                        %
% % % Release Date: November 18, 2015.                                       %
% % % Modified Date:                                                        %
% % % ===================================================================== %
% % % ===================================================================== %
% help GSA.m
% path = pwd;
% path = path(1:end);
% 
% %% Problem Definition
% funcNum =1;
% [Lb, Ub, dim] = funcRange(funcNum);  % for objFunc: twenty-three benchmark functions   
% 
% %% GSA Parameters
% para = struct;
% para.NGen=10000;        % Maximum Number of Iterations
% para.NP = 100;          % Population Size
% para.G0 = 100;         % GSA G0
% para.alfa = 20;        % GSA alfa
% para.Rpower = 1;       % GSA power of 'R'
% para.ElitistCheck=1; 
% 
% %% Main function
% Nr = 1;
% for run = 1:Nr
%     rand('state',sum(100*clock))
%     tic;
%     BestChart = GSA_func('objFunc',para,Lb, Ub, dim,funcNum);       
%     t = toc;
%     fprintf('R = %2d, time = %3.5f, error = %10.3e\n', run, t, BestChart(end))        
% end 
% 
