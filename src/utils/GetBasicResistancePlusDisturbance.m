function [output_args,disturbance] = GetBasicResistancePlusDisturbance( speed )

global M;
global g;
%计算列车运行基本阻力
%输入参数：
    %speed：列车运行速度,km/h
%输出参数：
    %阻力 单位：N/KN(牛每千牛)
    %W,使用的扰动
%% CRH380a
% a=0.57;
% b=0.0037;
% c=0.000123;

%% CR450    
% a=1.00817;
% b=0.001411;
% c=0.0001165;

%% CRH380B
a=0.55;
b=0.003622;
c=0.0001099;
output_args=a+b.*speed+c.*speed.*speed;

%% 扰动-符合截断正态分布
mu = 0;    % 均值
sigma = 100; % 标准差
% a = -41.08;    % 下限
% b = 41.08;     % 上限
a = -41.08;    % 下限
b = 41.08;     % 上限
pd = makedist('Normal','mu',mu,'sigma',sigma);
rng('shuffle')
% 将随机数截断到指定区间
x_truncated = truncate(pd, a, b);
% 生成符合截断正态分布的随机数
W = random(x_truncated, 1, 1);
W=W/(M*g*10^-3);
disturbance=W;
output_args=output_args+W;
end