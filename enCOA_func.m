function [best_fun,best_position,cuve_f,global_Cov] = enCOA_func(N,T,lb,ub,dim,fhd,varargin)
    %% 初始化参数与种群
    cuve_f = zeros(1,T); 
    X = initialization(N,dim,ub,lb); % 原始种群初始化函数
    global_Cov = zeros(1,T);
    Best_fitness = inf;
    best_position = zeros(1,dim);
    fitness_f = zeros(1,N);
    
    %% 历史最优池初始化（优化点1）
    M = 5; % 历史池大小，存储前M代最优解
    history_pool = zeros(M, dim);
    
    % 计算初始适应度并更新历史池
    for i=1:N
       fitness_f(i) = feval(fhd,X(i,:)',varargin{:});
       if fitness_f(i) < Best_fitness
           Best_fitness = fitness_f(i);
           best_position = X(i,:);
       end
    end
    history_pool(1,:) = best_position; % 首代最优存入历史池
    global_position = best_position; 
    global_fitness = Best_fitness;
    cuve_f(1) = Best_fitness;
    t = 1; 
    
    %% 主迭代循环
    while(t <= T)
        %% 1. 温度机制优化：自适应曲线+高斯扰动（优化点1）
        temp_max = 35;
        temp_min = 20;
        k = 0.8; % 温度下降速率参数（可调整）
        temp_base = temp_max - (temp_max - temp_min) * (t/T)^k; % 基础温度趋势
        temp = temp_base + 0.5 * randn; % 加高斯扰动（randn为标准正态分布）
        
        %% 2. 洞穴位置生成：历史最优池+莱维飞行（优化点2）
        % 更新历史池（循环存储，t>1时生效）
        if t > 1
            history_pool(mod(t-1, M)+1, :) = best_position; % 循环覆盖存储历史最优
        end
        % 从历史池中随机选取2个解生成洞穴位置
        idx = randi(M, 1, 2); % 随机选2个历史解索引
        Xa = history_pool(idx(1), :);
        Xb = history_pool(idx(2), :);
        Xshade = (Xa + Xb) / 2; % 基于历史解的洞穴中心
        Xshade = Xshade + 0.1 * levy_flight(dim); % 莱维飞行扰动（增强探索）
        
        %% 3. 竞争阶段优化：精英导向+定向移动（优化点3）
        Xfood = best_position; % 保留原始食物位置定义
        if temp > 30
            %% 夏季度假/竞争阶段
            C = 2 - (t/T); % 原始参数更新公式保留
            E = 0.2; % 精英比例（前20%为精英）
            [~, rank] = sort(fitness_f, 'ascend'); % 升序排序，获取排名
            elite_idx = rank(1:round(N*E)); % 精英个体索引
            
            for i = 1:N
                if rand < 0.5
                    % 夏季度假阶段：原始移动方式保留
                    Xnew(i,:) = X(i,:) + C*rand(1,dim).*(Xshade - X(i,:));
                else
                    % 竞争阶段：与精英个体竞争
                    z = elite_idx(randi(numel(elite_idx))); % 随机选择精英个体
                    if fitness_f(i) < fitness_f(z) % 当前个体更优，向洞穴靠近
                        Xnew(i,:) = X(i,:) + C * (Xshade - X(z,:));
                    else % 当前个体较差，反向逃离劣解
                        Xnew(i,:) = X(i,:) - C * (X(z,:) - Xshade);
                    end
                end
            end
        else
            %% 4. 觅食阶段优化：自适应摄食量+动态食物因子（优化点4）
            [~, rank] = sort(fitness_f, 'ascend'); % 更新个体排名
            C3_max = 3;
            m = 1;
            C3 = C3_max * (1 - t/T)^m; % 动态食物因子（线性下降）
            
            for i = 1:N
                p_i = 3 * (1 - rank(i)/N); % 自适应摄食量（排名越高p越大）
                P = 3*rand*fitness_f(i)/feval(fhd,Xfood',varargin{:}); % 原始概率计算
                
                if P > 2 % 食物过大，调整食物大小
                    Xfood_adj = exp(-1/p_i) .* Xfood; % 用自适应p_i计算
                    % 位置更新加入动态食物因子C3
                    for j = 1:dim
                        Xnew(i,j) = X(i,j) + cos(2*pi*rand)*C3*Xfood_adj(j)*p_i - sin(2*pi*rand)*C3*Xfood_adj(j)*p_i;
                    end
                else
                    % 位置更新使用自适应摄食量p_i
                    Xnew(i,:) = (X(i,:) - Xfood) * p_i + p_i * rand(1,dim) .* X(i,:);
                end
            end
        end
        
        %% 5. 边界处理优化：镜像反射法（优化点6）
%% 5. 边界处理优化：镜像反射法（优化点6）
for i=1:N
    for j=1:dim
        % 处理标量边界（如lb=-100，ub=100）和向量边界（如lb=[-100,-50], ub=[100,50]）
        if isscalar(lb) % 标量情况
            lb_j = lb;
            ub_j = ub;
        else % 向量情况
            lb_j = lb(j);
            ub_j = ub(j);
        end
        
        if Xnew(i,j) < lb_j
            Xnew(i,j) = lb_j + (lb_j - Xnew(i,j)); % 下边界镜像反射
        elseif Xnew(i,j) > ub_j
            Xnew(i,j) = ub_j - (Xnew(i,j) - ub_j); % 上边界镜像反射
        end
    end
end        
        %% 6. 混合策略：TLBO+模拟退火（优化点5）
        mean_pop = mean(X, 1); % 种群均值
        Teacher = best_position; % 教师为当前全局最优
        T_temp = 1 - t/T; % 退火温度（随迭代下降）
        
        for i=1:N
            % TLBO教学阶段
            Xi_tlbo = X(i,:) + rand*(Teacher - (1+rand)*mean_pop);
            % 计算新旧适应度
            fitness_old = fitness_f(i);
            fitness_new = feval(fhd, Xi_tlbo', varargin{:});
            delta_f = fitness_new - fitness_old;
            % 模拟退火接受准则
            if delta_f < 0 || rand < exp(-delta_f / (T_temp * t))
                Xnew(i,:) = Xi_tlbo;
                fitness_new = feval(fhd, Xnew(i,:)', varargin{:}); % 重新计算（确保边界后的值）
            end
        end
        
        %% 种群更新与最优解追踪
        global_position = Xnew(1,:);
        global_fitness = feval(fhd, global_position', varargin{:});
        
        for i=1:N
            new_fitness = feval(fhd, Xnew(i,:)', varargin{:});
            if new_fitness < global_fitness
                global_fitness = new_fitness;
                global_position = Xnew(i,:);
            end
            if new_fitness < fitness_f(i)
                fitness_f(i) = new_fitness;
                X(i,:) = Xnew(i,:);
                if fitness_f(i) < Best_fitness
                    Best_fitness = fitness_f(i);
                    best_position = X(i,:);
                end
            end
        end
        global_Cov(t) = global_fitness;
        cuve_f(t) = Best_fitness;
        t = t + 1;
    end
    best_fun = Best_fitness;
end

%% 辅助函数：莱维飞行计算（优化点2）
function levy = levy_flight(dim)
    beta = 1.5;
    sigma = (gamma(1+beta)*sin(pi*beta/2)/(gamma((1+beta)/2)*beta*2^((beta-1)/2)))^(1/beta);
    u = randn(1,dim)*sigma;
    v = randn(1,dim);
    levy = u ./ abs(v).^(1/beta);
end

%% 原始辅助函数保留（未修改）
function y = p_obj(x)   % 原概率计算函数（觅食阶段仍使用原始逻辑，但p_i已优化）
    y = 0.2*(1/(sqrt(2*pi)*3))*exp(-(x-25).^2/(2*3.^2));
end