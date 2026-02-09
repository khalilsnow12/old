function [best_fun, best_position, curve_f, global_Cov] = ECOA_func(N, T, lb, ub, dim, fhd, varargin)
    % 增强小龙虾优化算法(ECOA)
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
    %   global_Cov - 全局最优解的相关信息(此处留空)
    
    % 算法参数初始化
    C3 = 2;               % 食物大小判断参数
    gamma = 1.1;          % 帐篷混沌映射因子
    curve_f = zeros(1, T); % 存储迭代过程最优函数值
    
    % 1. 初始化阶段：帐篷混沌映射生成种群
    X = zeros(N, dim);
    for i = 1:N
        % 帐篷混沌映射初始化
        x0 = rand(1);
        for j = 1:dim
            if x0 <= 0.5
                x0 = gamma * x0;
            else
                x0 = gamma * (1 - x0);
            end
            X(i, j) = lb + x0 * (ub - lb);  % 映射到搜索空间
        end
    end
    
    % 计算初始适应度
    fitness = zeros(N, 1);
    for i = 1:N
        fitness(i) = feval(fhd,X(i, :)',varargin{:});
    end
    
    % 初始化全局最优和种群最优
    [min_fitness, min_idx] = min(fitness);
    best_position = X(min_idx, :);  % 当前评估最优解X_G
    pop_best_position = X(min_idx, :);  % 当前种群最优解X_L
    best_fun = min_fitness;
    prev_best = best_position;  % 上代最优解
    
    % 2. 主迭代循环
    for t = 1:T
        % 2.1 环境温度计算
        temp = rand * 15 + 20;  % 生成温度
        
        % 2.2 夏季逃亡阶段（温度>30℃，勘探阶段）
        if temp > 30
            % 计算洞穴位置
            X_shade = (best_position + pop_best_position) / 2;
            
            for i = 1:N
                % 生成非线性动态因子C_new
                C_new = 2 - exp(-t^2 / (T * rand));
                
                if rand < 0.5  % 无竞争情况
                    % 改进位置更新公式
                    X(i, :) = X(i, :) + C_new * rand * (X_shade - X(i, :));
                else  % 有竞争情况
                    % 随机选择种群中的一个个体
                    z = randi(N);
                    X(i, :) = X(i, :) - X(z, :) + X_shade;
                end
                
                % 边界处理
                X(i, :) = max(min(X(i, :), ub), lb);
            end
        % 2.3 觅食阶段（温度≤30℃，开发阶段）
        else
            X_food = best_position;  % 食物位置为当前最优解
            
            for i = 1:N
                % 食物大小判断
                F_i = fitness(i);
                F_ref = 1000;  % 参考食物大小（假设值）
                Q = C3 * rand * (F_i / F_ref);
                
                if Q > (C3 + 1) / 2  % 食物过大，撕碎后进食
                    X_food_new = exp(-Q + 1) * X_food;
                    theta = 2 * pi * rand;
                    X(i, :) = X(i, :) + X_food_new * (cos(theta) - sin(theta));
                else  % 食物适中，直接移动
                    X(i, :) = (X(i, :) - X_food) * rand + rand * X(i, :);
                end
                
                % 边界处理
                X(i, :) = max(min(X(i, :), ub), lb);
            end
        end
        
        % 3. 正交折射反向学习策略（后期迭代增强）
        if t > T * 0.7  % 仅在迭代后期执行
            % 3.1 透镜成像反向解生成
            k = (1 + (t/T)^2)^10;  % 动态缩放因子
            X_ref = (ub + lb) / 2;  % 参考点
            
            for i = 1:N
                X_rev = X_ref + (X_ref / k) - (X(i, :) / k);  % 反向解公式
                X_rev = max(min(X_rev, ub), lb);  % 边界处理
                
                % 3.2 正交实验设计筛选（简化实现）
                % 此处使用随机维度组合模拟正交设计效果
                for j = 1:dim
                    if rand < 0.5
                        X_rev(j) = X(i, j);  % 随机保留原解维度
                    end
                end
                
                % 3.3 贪婪选择
                fun_original = feval(fhd,X(i, :)',varargin{:});
                fun_rev = feval(fhd,X_rev',varargin{:});
                if fun_rev < fun_original
                    X(i, :) = X_rev;
                    fitness(i) = fun_rev;
                end
            end
            
            % 更新种群最优
            [new_min_fitness, new_min_idx] = min(fitness);
            if new_min_fitness < best_fun
                best_fun = new_min_fitness;
                best_position = X(new_min_idx, :);
            end
        end
        
        % 4. 更新全局最优和种群最优
        for i = 1:N
            fitness(i) = feval(fhd,X(i, :)',varargin{:});
        end
        
        [current_min_fitness, current_min_idx] = min(fitness);
        if current_min_fitness < best_fun
            best_fun = current_min_fitness;
            best_position = X(current_min_idx, :);
        end
        pop_best_position = X(current_min_idx, :);  % 更新种群最优解
        
        % 记录迭代最优值
        curve_f(t) = best_fun;
        
%         % 输出迭代进度
%         if mod(t, 10) == 0
%             fprintf('迭代 %d/%d，当前最优值: %f\n', t, T, best_fun);
%         end
    end
    
%     % 输出最终结果
%     fprintf('算法结束，全局最优函数值: %f\n', best_fun);
%     fprintf('全局最优位置: ');
%     fprintf('%f ', best_position);
%     fprintf('\n');
    
    % 初始化未使用的输出参数
    global_Cov = [];
end