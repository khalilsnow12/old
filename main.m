clear all
close all
% mex cec14_func.cpp -DWINDOWS
func_num=1;
dim=30;
lb=-100;
ub=100;
N=100;
T=500;
runs=2;
para = struct;
para.G0 = 100;         % GSA G0
para.alfa = 20;        % GSA alfa
para.Rpower = 1;       % GSA power of 'R'
para.ElitistCheck=1; 
fhd=str2func('cec14_func');
for i=1:30
    func_num=i;
    for j=1:runs
        [PSO(i).gbest(j,:),PSO(i).gbestval(j,:),PSO(i).con(j,:)]= PSO_func(fhd,dim,N,T,lb,ub,func_num);
        [TSA(i).gbest(j,:),TSA(i).gbestval(j,:),TSA(i).con(j,:)]= TSA_func(fhd,dim,N,T,lb,ub,func_num);
        [GWO(i).gbest(j,:),GWO(i).gbestval(j,:),GWO(i).con(j,:)]= GWO_func(fhd,dim,N,T,lb,ub,func_num);
        [AO(i).gbest(j,:),AO(i).gbestval(j,:),AO(i).con(j,:)]= AO_func(N,T,lb,ub,dim,fhd,func_num);
        [GSA(i).gbest(j,:),GSA(i).gbestval(j,:),GSA(i).con(j,:)]= GSA_func(fhd,N,T,para,lb,ub,dim,func_num);
        [COA(i).gbest(j,:),COA(i).gbestval(j,:),COA(i).con(j,:)]= COA_func(N,T,lb,ub,dim,fhd,func_num);
        [enCOA(i).gbest(j,:),enCOA(i).gbestval(j,:),enCOA(i).con(j,:)]= enCOA_func(N,T,lb,ub,dim,fhd,func_num);
        [ICOA(i).gbest(j,:),ICOA(i).gbestval(j,:),ICOA(i).con(j,:)]= ICOA_func(N, T, lb, ub, dim, fhd, func_num);
%        [ECOA(i).gbest(j,:),ECOA(i).gbestval(j,:),ECOA(i).con(j,:)]= ECOA_func(N, T, lb, ub, dim, fhd, func_num);

    end
    PSO(i).conmean=mean(PSO(i).con);
    TSA(i).conmean=mean(TSA(i).con);
    GWO(i).conmean=mean(GWO(i).con);
    AO(i).conmean=mean(AO(i).con);
    GSA(i).conmean=mean(GSA(i).con);
    COA(i).conmean=mean(COA(i).con);
    enCOA(i).conmean=mean(enCOA(i).con);
    ICOA(i).conmean=mean(ICOA(i).con);
%    ECOA(i).conmean=mean(ECOA(i).con);

    PSO(i).bestmean=mean(PSO(i).gbestval);
    TSA(i).bestmean=mean(TSA(i).gbestval);
    GWO(i).bestmean=mean(GWO(i).gbestval);
    AO(i).bestmean=mean(AO(i).gbestval);
    GSA(i).bestmean=mean(GSA(i).gbestval);
    COA(i).bestmean=mean(COA(i).gbestval);
    enCOA(i).bestmean=mean(enCOA(i).gbestval);
    ICOA(i).bestmean=mean(ICOA(i).gbestval);
%    ECOA(i).bestmean=mean(ECOA(i).gbestval);
   

%    bestresult(i,:)=[PSO(i).bestmean,TSA(i).bestmean,GWO(i).bestmean,AO(i).bestmean,GSA(i).bestmean,COA(i).bestmean,enCOA(i).bestmean,ICOA(i).bestmean,ECOA(i).bestmean];
    bestresult(i,:)=[PSO(i).bestmean,TSA(i).bestmean,GWO(i).bestmean,AO(i).bestmean,GSA(i).bestmean,COA(i).bestmean,enCOA(i).bestmean,ICOA(i).bestmean];

    figure(i)
    semilogy(PSO(i).conmean,'LineWidth',1,'color','g');
    hold on
    semilogy(TSA(i).conmean,'LineWidth',1,'color','b');
    semilogy(GWO(i).conmean,'LineWidth',1,'color','y');
    semilogy(AO(i).conmean,'LineWidth',1,'color','c');
    semilogy(GSA(i).conmean,'LineWidth',1,'color','k');
    semilogy(COA(i).conmean,'LineWidth',1,'color',[0.5, 0.2, 0.7]);
    semilogy(enCOA(i).conmean,'LineWidth',1,'color','r');
    semilogy(ICOA(i).conmean,'LineWidth',1,'color',[0.85, 0.65, 0.13]);
%    semilogy(ECOA(i).conmean,'LineWidth',1);

%    legend('PSO','TSA','GWO','AO','GSA','COA','enCOA','ICOA','ECOA')
    legend('PSO','TSA','GWO','AO','GSA','COA','enCOA','ICOA')

    title(['Convergence curve of F',num2str(i)])
    xlabel('Iteration');
    ylabel('Best score obtained so far');
    drawnow
end



% for i=1:29
% eval(['load input_data/shift_data_' num2str(i) '.txt']);
% eval(['O=shift_data_' num2str(i) '(1:10);']);
% f(i)=cec14_func(O',i);i,f(i)
% end