function [ Force ] = GetTractionForcePlusDisturbance( v )
%计算最大列车牵引力（牵引特性曲线外包络）
%输入参数：
    %v 列车速度，单位：km/h
%输出参数：
    %Force 列车再生制动力 单位：KN    
%HXD2牵引特性
% %CRH380a
% if v==0
%     Force=225;
% else
%     Force=(v>0 & v<=50).*(225)+(50<v & v<=175).*(-0.296.*v+239.8)+(175<v & v<=350).*(32900./v);
% end

% CRH380B
if v==0
    Force=260;
else
    Force=(v>0 & v<=145).*(-0.227.*v+260)+(145<v & v<=350).*(33120./v);
end
if isnan(Force)
    Force=260;
end
%% 扰动-符合截断正态分布
mu = 0;    % 均值
sigma = 100; % 标准差
a = -14;    % 下限
b = 14;     % 上限
pd = makedist('Normal','mu',mu,'sigma',sigma);
rng('shuffle')
% 将随机数截断到指定区间
x_truncated = truncate(pd, a, b);
% 生成符合截断正态分布的随机数
W = random(x_truncated, 1, 1);
Force=Force+W;
% %CR450
% Force=(v>=0 & v<=160).*(-0.242.*v+267)+(160<v & v<=400).*(36512./v);
% if isnan(Force)
%     Force=267;
% end
end