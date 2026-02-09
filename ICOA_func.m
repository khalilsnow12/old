function [best_fun, best_position, curve_f, global_Cov] = ICOA_func(N, T, lb, ub, dim, fhd, varargin)
    % 改进小龙虾优化算法(ICOA)
    % 输入参数:
    %   N - 种群大小
    %   T - 最大迭代次数
    %   lb - 搜索空间下界
    %   ub - 搜索空间上界
    %   dim - 问题维度
    %   fhd - 目标函数句柄
    % 输出参数:
    %   best_fun - 全局最优函数值
    %   best_position - 全局最优位置
    %   curve_f - 迭代过程中最优函数值的变化曲线
    %   global_Cov - 全局最优解的相关信息(此处未使用，留空)
    
    % 算法参数初始化
    C1 = 1;           % 摄食量计算参数
    C3 = 2;           % 食物大小判断参数
    mu = 25;          % 正态分布均值
    sigma = 5;        % 正态分布标准差
    curve_f = zeros(1, T);  % 存储每次迭代的最优函数值
    
    % 1. 初始化阶段
    % 1.1 混沌映射初始化种群
    X = zeros(N, dim);
    X_rob = zeros(N, dim);
    x0 = rand(1);  % 混沌映射初始值
    for i = 1:N
        % Logistic混沌映射生成初始种群
        x = x0;
        for j = 1:dim
            x = 2.5 * x * (1 - x);
            X(i, j) = lb + x * (ub - lb);  % 映射到搜索空间
        end
        x0 = x;  % 更新混沌映射初始值
    end
    
%     % 1.2 随机反向学习(ROBL)
%     for i = 1:N
%         % 生成反向解
%         for j = 1:dim
%             J = rand();
%             X_rob(i, j) = ub + lb - J * X(i, j);
%             % 确保反向解在搜索空间内
%             X_rob(i, j) = max(min(X_rob(i, j), ub), lb);
%         end
%         
%         % 选择机制：保留更优解
%         fun_val = feval(fhd,X(i,:)',varargin{:});
%         rob_fun_val = feval(fhd,X_rob(i, :)',varargin{:});
%         if rob_fun_val < fun_val
%             X(i, :) = X_rob(i, :);
%         end
%     end
    
% 1.2 简化的随机反向学习(削弱版)
for i = 1:N
    % 生成反向解：移除随机因子J，使用固定映射
    for j = 1:dim
        % 简化公式：X_rob = ub + lb - X(i,j)（无随机扰动）
        X_rob(i, j) = ub + lb - X(i, j);
        % 边界处理（保留）
        X_rob(i, j) = max(min(X_rob(i, j), ub), lb);
    end
    
    % 选择机制：随机保留原解或反向解（不比较优劣）
    if rand < 0.5  % 50%概率随机选择，不考虑适应度
        X(i, :) = X_rob(i, :);
    end
    % 移除原有的适应度比较步骤，不再筛选更优解
end

    % 计算初始种群的适应度
    fitness = zeros(N, 1);
    for i = 1:N
        fitness(i) = feval(fhd,X(i,:)',varargin{:});
    end
    
    % 找到初始全局最优解
    [min_fitness, min_idx] = min(fitness);
    best_position = X(min_idx, :);
    best_fun = min_fitness;
    prev_best_position = best_position;  % 上代最优解
    
    % 2. 迭代优化阶段
    for t = 1:T
        % 步骤1: 温度与环境参数更新
        temp = rand * 15 + 20;  % 生成环境温度(°C)
        
        % 计算小龙虾摄食量p(正态分布)
        p = C1 * (1 / (sigma * sqrt(2 * pi))) * exp(-((temp - mu) ^ 2) / (2 * sigma ^ 2));
        
        % 步骤2: 行为决策(温度驱动)
        if temp > 30  % 高温避暑阶段
            % 计算避暑洞穴位置
            X_shade = (best_position + prev_best_position) / 2;
            
            for i = 1:N
                if rand < 0.5  % 无竞争
                    % 改进参数C2(非线性衰减)
                    C2 = 2 * (2 - exp(-(t * rand) / 2));
                    % 无竞争避暑位置更新
                    X(i, :) = X(i, :) + C2 * rand * (X_shade - X(i, :));
                else  % 有竞争
                    % 随机选择一个个体参与竞争
                    z = randi(N);
                    % 竞争洞穴位置更新
                    X(i, :) = X(i, :) - X(i, :) + X_shade + X(z, :);
                end
                
                % 确保个体在搜索空间内
                X(i, :) = max(min(X(i, :), ub), lb);
            end
        else  % 觅食阶段(temp ≤ 30°C)
            X_food = best_position;  % 食物位置为当前最优解
            
            for i = 1:N
                % 食物大小判断
                F_i = fitness(i);
                F_1000 = 1000;  % 假设的参考食物大小
                Q = C3 * rand * (F_i / F_1000);
                
                if Q > (C3 + 1) / 2  % 大食物:撕碎后进食
                    X_food_new = exp(-Q + 1) * X_food;
                    % 位置更新
                    theta = 2 * pi * rand;
                    X(i, :) = X(i, :) + X_food_new * p * (cos(theta) - sin(theta));
                else  % 小食物:直接进食
                    % 位置更新
                    X(i, :) = (X(i, :) - X_food) * p + p * rand * X(i, :);
                end
                
                % 确保个体在搜索空间内
                X(i, :) = max(min(X(i, :), ub), lb);
            end
        end
        
        % 步骤3: 柯西变异(改进策略)
        % 对最优个体进行柯西变异
        Y_best = best_position;
        % 生成柯西分布随机数
        cauchy_rand = tan(pi * (rand(1, dim) - 0.5));
        Y_new = Y_best .* (1 + cauchy_rand);
        
        % 确保变异后个体在搜索空间内
        Y_new = max(min(Y_new, ub), lb);
        
        % 贪婪选择
        Y_best_fun = feval(fhd,Y_best',varargin{:});
        Y_new_fun = feval(fhd,Y_new',varargin{:});
        if Y_new_fun < Y_best_fun
            best_position = Y_new;
            best_fun = Y_new_fun;
        end
        
        % 更新上代最优解
        prev_best_position = X(min_idx, :);
        
        % 计算当前种群的适应度
        for i = 1:N
            fitness(i) = feval(fhd,X(i, :)',varargin{:});
        end
        
        % 更新全局最优解
        [current_min_fitness, current_min_idx] = min(fitness);
        if current_min_fitness < best_fun
            best_fun = current_min_fitness;
            best_position = X(current_min_idx, :);
        end
        
        % 记录当前迭代的最优函数值
        curve_f(t) = best_fun;
        
%         % 显示迭代进度
%         if mod(t, 10) == 0
%             fprintf('迭代 %d/%d, 最优函数值: %f\n', t, T, best_fun);
%         end
    end
    
%     % 输出最终结果
%     fprintf('算法结束，全局最优函数值: %f\n', best_fun);
%     fprintf('全局最优位置: ');
%     fprintf('%f ', best_position);
%     fprintf('\n');
    
    % 此处global_Cov未使用，设为空
    global_Cov = [];
end