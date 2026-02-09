clear all
close all
% mex cec14_func.cpp -DWINDOWS
func_num = 1;
dim = 10;
lb = -100;
ub = 100;
N = 100;
T = 500;
runs = 2;
fhd = str2func('cec14_func');

% 初始化存储均值和标准差的数组
ICOA_mean = zeros(1, 30);
ICOA_std = zeros(1, 30);

for i = 1:30
    func_num = i;
    for j = 1:runs
        [ICOA(i).gbest(j,:), ICOA(i).gbestval(j,:), ICOA(i).con(j,:)] = ICOA_func(N, T, lb, ub, dim, fhd, func_num);
    end
    ICOA(i).conmean = mean(ICOA(i).con);
    % 确保 COA(i).bestmean 是标量
    ICOA(i).bestmean = mean(ICOA(i).gbestval(:)); 
    ICOA(i).beststd = std(ICOA(i).gbestval(:));  % 计算标准差
    
    bestresult(i,:) = [ICOA(i).bestmean];
    ICOA_mean(i) = ICOA(i).bestmean;  % 存储均值
    ICOA_std(i) = ICOA(i).beststd;    % 存储标准差
    
end

% 输出统计结果
fprintf('Function\tMean\t\tStd\n');
for i = 1:30
    fprintf('F%d\t\t%.6f\t%.6f\n', i, ICOA_mean(i), ICOA_std(i));
end