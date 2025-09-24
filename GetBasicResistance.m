function [output_args] = GetBasicResistance( speed )
%计算列车运行基本阻力
%输入参数：
    %speed：列车运行速度,km/h
%输出参数：
    %阻力 单位：N/KN(牛每千牛)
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
end
