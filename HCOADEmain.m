clear all
close all
% mex cec14_func.cpp -DWINDOWS
func_num=1;
dim=10;
lb=-100;
ub=100;
N=50;
T=200;
runs=2;
fhd=str2func('cec14_func');
for i=1:30
    func_num=i;
    for j=1:runs
%         [PSO(i).gbest(j,:),PSO(i).gbestval(j,:),PSO(i).con(j,:)]= PSO_func(fhd,dim,N,T,lb,ub,func_num);
%         [TSA(i).gbest(j,:),TSA(i).gbestval(j,:),TSA(i).con(j,:)]= TSA_func(fhd,dim,N,T,lb,ub,func_num);
%         [GWO(i).gbest(j,:),GWO(i).gbestval(j,:),GWO(i).con(j,:)]= GWO_func(fhd,dim,N,T,lb,ub,func_num);
%         [COA(i).gbest(j,:),COA(i).gbestval(j,:),COA(i).con(j,:)]= COA_func(N,T,lb,ub,dim,fhd,func_num);
        [ECOA(i).gbest(j,:),ECOA(i).gbestval(j,:),ECOA(i).con(j,:)]= ECOA_func(N, T, lb, ub, dim, fhd, func_num);
    end
%     PSO(i).conmean=mean(PSO(i).con);
%     TSA(i).conmean=mean(TSA(i).con);
%     GWO(i).conmean=mean(GWO(i).con);
%     COA(i).conmean=mean(COA(i).con);
    ECOA(i).conmean=mean(ECOA(i).con);
%     PSO(i).bestmean=mean(PSO(i).gbestval);
%     TSA(i).bestmean=mean(TSA(i).gbestval);
%     GWO(i).bestmean=mean(GWO(i).gbestval);
%     COA(i).bestmean=mean(COA(i).gbestval);
    ECOA(i).bestmean=mean(ECOA(i).gbestval);
    bestresult(i,:)=[ECOA(i).bestmean];
    figure(i)
%     semilogy(PSO(i).conmean,'LineWidth',1);
%     hold on
%     semilogy(TSA(i).conmean,'LineWidth',1);
%     semilogy(GWO(i).conmean,'LineWidth',1);
%     semilogy(COA(i).conmean,'LineWidth',1);
    semilogy(ECOA(i).conmean,'LineWidth',1);
    legend('ECOA')
    title(['Convergence curve of F',num2str(i)])
    xlabel('Iteration');
    ylabel('Best score obtained so far');
    drawnow
end
