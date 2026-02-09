clear all
close all
% mex cec14_func.cpp -DWINDOWS
func_num = 1;
dim = 100;
lb = -100;
ub = 100;
N = 100;
T = 500;
para = struct;
para.G0 = 100;         % GSA G0
para.alfa = 20;        % GSA alfa
para.Rpower = 1;       % GSA power of 'R'
para.ElitistCheck=1; 
runs = 2;
fhd = str2func('cec14_func');

% 初始化存储统计数据的数组
enCOA_mean = zeros(1, 30);
enCOA_std = zeros(1, 30);
enCOA_max = zeros(1, 30);
enCOA_min = zeros(1, 30);

COA_mean = zeros(1, 30);
COA_std = zeros(1, 30);
COA_max = zeros(1, 30);
COA_min = zeros(1, 30);
%  % 创建结果存储目录
%  if ~exist('results', 'dir')
%      mkdir('results');
%  end

% 处理每个测试函数
for i = 1:30
    func_num = i;
%     fprintf('正在测试函数 F%d...\n', i);
    
 % 存储ECOA算法每次运行的最优值
    enCOA_runs_best = zeros(runs, 1);
    COA_runs_best = zeros(runs, 1);
    PSO_runs_best = zeros(runs,1);
    TSA_runs_best = zeros(runs,1);
    GWO_runs_best = zeros(runs,1);
    AO_runs_best = zeros(runs,1);
    GSA_runs_best = zeros(runs,1);
    ICOA_runs_best = zeros(runs,1);
    ECOA_runs_best = zeros(runs,1);

    for j = 1:runs
        % 调用优化算法
        [enCOA(i).gbest(j,:), enCOA(i).gbestval(j,:), enCOA(i).con(j,:)] = enCOA_func(N, T, lb, ub, dim, fhd, func_num);
        [COA(i).gbest(j,:), COA(i).gbestval(j,:), COA(i).con(j,:)] = COA_func(N, T, lb, ub, dim, fhd, func_num);
        [PSO(i).gbest(j,:),PSO(i).gbestval(j,:),PSO(i).con(j,:)]= PSO_func(fhd,dim,N,T,lb,ub,func_num);
        [TSA(i).gbest(j,:),TSA(i).gbestval(j,:),TSA(i).con(j,:)]= TSA_func(fhd,dim,N,T,lb,ub,func_num);
        [GWO(i).gbest(j,:),GWO(i).gbestval(j,:),GWO(i).con(j,:)]= GWO_func(fhd,dim,N,T,lb,ub,func_num);
        [AO(i).gbest(j,:),AO(i).gbestval(j,:),AO(i).con(j,:)]= AO_func(N,T,lb,ub,dim,fhd,func_num);
        [GSA(i).gbest(j,:),GSA(i).gbestval(j,:),GSA(i).con(j,:)]= GSA_func(fhd,N,T,para,lb,ub,dim,func_num);
        [ICOA(i).gbest(j,:),ICOA(i).gbestval(j,:),ICOA(i).con(j,:)]= ICOA_func(N, T, lb, ub, dim, fhd, func_num);
        [ECOA(i).gbest(j,:),ECOA(i).gbestval(j,:),ECOA(i).con(j,:)]= ECOA_func(N, T, lb, ub, dim, fhd, func_num);

        % 存储ECOA算法本次运行的最优值
        enCOA_runs_best(j) = enCOA(i).gbestval(j);
        COA_runs_best(j) = COA(i).gbestval(j);
        PSO_runs_best(j) = PSO(i).gbestval(j);
        TSA_runs_best(j) = TSA(i).gbestval(j);
        GWO_runs_best(j) = GWO(i).gbestval(j);
        AO_runs_best(j) = AO(i).gbestval(j);
        GSA_runs_best(j) = GSA(i).gbestval(j);
        ICOA_runs_best(j) = ICOA(i).gbestval(j);
        ECOA_runs_best(j) = ECOA(i).gbestval(j);

        
%         % 输出详细调试信息
%         fprintf('  运行 %d/%d: 最优值 = %.16e\n', j, runs, enCOA(i).gbestval(j));
    end
    
    % 计算ECOA算法统计量
    enCOA(i).bestmean = mean(enCOA_runs_best);
    enCOA(i).beststd = std(enCOA_runs_best);
    enCOA(i).bestmax = max(enCOA_runs_best);
    enCOA(i).bestmin = min(enCOA_runs_best);
    
    % 计算COA算法统计量
    COA(i).bestmean = mean(COA_runs_best);
    COA(i).beststd = std(COA_runs_best);
    COA(i).bestmax = max(COA_runs_best);
    COA(i).bestmin = min(COA_runs_best);

    PSO(i).bestmean = mean(PSO_runs_best);
    PSO(i).beststd = std(PSO_runs_best);
    PSO(i).bestmax = max(PSO_runs_best);
    PSO(i).bestmin = min(PSO_runs_best);

    GWO(i).bestmean = mean(GWO_runs_best);
    GWO(i).beststd = std(GWO_runs_best);
    GWO(i).bestmax = max(GWO_runs_best);
    GWO(i).bestmin = min(GWO_runs_best);

    TSA(i).bestmean = mean(TSA_runs_best);
    TSA(i).beststd = std(TSA_runs_best);
    TSA(i).bestmax = max(TSA_runs_best);
    TSA(i).bestmin = min(TSA_runs_best);

    AO(i).bestmean = mean(AO_runs_best);
    AO(i).beststd = std(AO_runs_best);
    AO(i).bestmax = max(AO_runs_best);
    AO(i).bestmin = min(AO_runs_best);

    GSA(i).bestmean = mean(GSA_runs_best);
    GSA(i).beststd = std(GSA_runs_best);
    GSA(i).bestmax = max(GSA_runs_best);
    GSA(i).bestmin = min(GSA_runs_best);

    ICOA(i).bestmean = mean(ICOA_runs_best);
    ICOA(i).beststd = std(ICOA_runs_best);
    ICOA(i).bestmax = max(ICOA_runs_best);
    ICOA(i).bestmin = min(ICOA_runs_best);

    ECOA(i).bestmean = mean(ECOA_runs_best);
    ECOA(i).beststd = std(ECOA_runs_best);
    ECOA(i).bestmax = max(ECOA_runs_best);
    ECOA(i).bestmin = min(ECOA_runs_best);
    % 存储ECOA算法统计结果
    enCOA_mean(i) = enCOA(i).bestmean;
    enCOA_std(i) = enCOA(i).beststd;
    enCOA_max(i) = enCOA(i).bestmax;
    enCOA_min(i) = enCOA(i).bestmin;

    COA_mean(i) = COA(i).bestmean;
    COA_std(i) = COA(i).beststd;
    COA_max(i) = COA(i).bestmax;
    COA_min(i) = COA(i).bestmin;

    PSO_mean(i) = PSO(i).bestmean;
    PSO_std(i) = PSO(i).beststd;
    PSO_max(i) = PSO(i).bestmax;
    PSO_min(i) = PSO(i).bestmin;

    TSA_mean(i) = TSA(i).bestmean;
    TSA_std(i) = TSA(i).beststd;
    TSA_max(i) = TSA(i).bestmax;
    TSA_min(i) = TSA(i).bestmin;

     GWO_mean(i) = GWO(i).bestmean;
    GWO_std(i) = GWO(i).beststd;
    GWO_max(i) = GWO(i).bestmax;
    GWO_min(i) = GWO(i).bestmin;

     AO_mean(i) = AO(i).bestmean;
    AO_std(i) = AO(i).beststd;
    AO_max(i) = AO(i).bestmax;
    AO_min(i) = AO(i).bestmin;

    GSA_mean(i) = GSA(i).bestmean;
    GSA_std(i) = GSA(i).beststd;
    GSA_max(i) = GSA(i).bestmax;
    GSA_min(i) = GSA(i).bestmin;

    ICOA_mean(i) = ICOA(i).bestmean;
    ICOA_std(i) = ICOA(i).beststd;
    ICOA_max(i) = ICOA(i).bestmax;
    ICOA_min(i) = ICOA(i).bestmin;

    ECOA_mean(i) = ECOA(i).bestmean;
    ECOA_std(i) = ECOA(i).beststd;
    ECOA_max(i) = ECOA(i).bestmax;
    ECOA_min(i) = ECOA(i).bestmin;
%     % 保存ECOA算法详细结果到文件
%     enCOA_result_file = sprintf('results/ECOA_F%d_results.txt', i);
%     save(enCOA_result_file, 'enCOA_runs_best', '-ascii');
% 
%          % 保存COA算法详细结果到文件
%     COA_result_file = sprintf('results/COA_F%d_results.txt', i);
%     save(COA_result_file, 'COA_runs_best', '-ascii');
% %     
%     % 输出当前函数的统计结果
%     fprintf('  函数 F%d 统计结果:\n', i);
%     fprintf('    均值: %.6e\n', enCOA_mean(i));
%     fprintf('    标准差: %.6e\n', enCOA_std(i));
%     fprintf('    最大值: %.6e\n', enCOA_max(i));
%     fprintf('    最小值: %.6e\n\n', enCOA_min(i));
end

% 最终输出所有函数的统计结果摘要
fprintf('==========================================================\n');
fprintf('enCOA算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, enCOA_mean(i), enCOA_std(i), enCOA_max(i), enCOA_min(i));
end

% 最终输出所有函数的COA算法统计结果摘要
fprintf('==========================================================\n');
fprintf('COA算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, COA_mean(i), COA_std(i), COA_max(i), COA_min(i));
end

fprintf('==========================================================\n');
fprintf('PSO算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, PSO_mean(i), PSO_std(i), PSO_max(i), PSO_min(i));
end

fprintf('==========================================================\n');
fprintf('TSA算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, TSA_mean(i), TSA_std(i), TSA_max(i), TSA_min(i));
end

fprintf('==========================================================\n');
fprintf('GWO算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, GWO_mean(i), GWO_std(i), GWO_max(i), GWO_min(i));
end

fprintf('==========================================================\n');
fprintf('AO算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, AO_mean(i), AO_std(i), AO_max(i), AO_min(i));
end

fprintf('==========================================================\n');
fprintf('GSA算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, GSA_mean(i), GSA_std(i), GSA_max(i), GSA_min(i));
end

fprintf('==========================================================\n');
fprintf('ICOA算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, ICOA_mean(i), ICOA_std(i), ICOA_max(i), ICOA_min(i));
end

fprintf('==========================================================\n');
fprintf('ECOA算法测试函数统计结果摘要:\n');
fprintf('----------------------------------------------------------\n');
fprintf('函数\t\t均值\t\t\t标准差\t\t\t最大值\t\t\t最小值\n');
fprintf('----------------------------------------------------------\n');

for i = 1:30
    fprintf('F%-2d\t\t%.6e\t%.6e\t%.6e\t%.6e\n', ...
            i, ECOA_mean(i), ECOA_std(i), ECOA_max(i), ECOA_min(i));
end
 fprintf('==========================================================\n');
% fprintf('详细结果已保存到 results 文件夹\n');


% % 可视化结果
% figure('Position', [100, 100, 1200, 600]);
% 
% % 均值柱状图
% subplot(2, 2, 1);
% bar(1:30, enCOA_mean, 'b');
% grid on;
% title('enCOA均值 (Mean)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % 标准差柱状图
% subplot(2, 2, 2);
% bar(1:30, enCOA_std, 'r');
% grid on;
% title('enCOA标准差 (Std)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % 最大值柱状图
% subplot(2, 2, 3);
% bar(1:30, enCOA_max, 'g');
% grid on;
% title('enCOA最大值 (Max)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % 最小值柱状图
% subplot(2, 2, 4);
% bar(1:30, enCOA_min, 'm');
% grid on;
% title('enCOA最小值 (Min)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % 可视化COA算法结果
% figure('Position', [100, 100, 1200, 600]);
% 
% % COA算法均值柱状图
% subplot(2, 2, 1);
% bar(1:30, COA_mean, 'b');
% grid on;
% title('COA算法均值 (Mean)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % COA算法标准差柱状图
% subplot(2, 2, 2);
% bar(1:30, COA_std, 'r');
% grid on;
% title('COA算法标准差 (Std)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % COA算法最大值柱状图
% subplot(2, 2, 3);
% bar(1:30, COA_max, 'g');
% grid on;
% title('COA算法最大值 (Max)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);
% 
% % COA算法最小值柱状图
% subplot(2, 2, 4);
% bar(1:30, COA_min, 'm');
% grid on;
% title('COA算法最小值 (Min)');
% xlabel('函数编号');
% ylabel('值');
% xticks(1:30);

