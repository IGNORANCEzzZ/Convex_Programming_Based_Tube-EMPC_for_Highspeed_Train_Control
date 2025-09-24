function [v]=testfun(E)
%% 这个函数的功能是计算最大扰动折算到时间状态方程上有多大
v=100./sqrt(2.*(E+9.434))-100./sqrt(2.*(E));
end