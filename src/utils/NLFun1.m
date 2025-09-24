function [FE,FE_Diffzzz]=NLFun1(E)
%输入：E，m/s
%输出FE，函数�??
%输出FE_Diff,导数�?

if abs(E)<0.0001
    FE=0.001;
    FE_Diffzzz=10;
else
    FE=(2.*E).^0.5;
    FE_Diffzzz=(2.*E).^-0.5;
end

FE(FE>1e8)=0;
FE_Diffzzz(FE_Diffzzz>1)=1;
end