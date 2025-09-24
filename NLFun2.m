function [FE2,FE_Diff2]=NLFun2(E)
%è¾“å…¥ï¼šEï¼Œm/s
%è¾“å‡ºFEï¼Œå‡½æ•°å??
%è¾“å‡ºFE_Diff,å¯¼æ•°å€?
[row,col]=size(E);

FE2=(2.*E).^-0.5;
FE_Diff2=-(2.*E).^-1.5;

if col>=2||row>=2
    if E(1)<0.001 && E(2)>=0.001 
        FE2(1)=10;
        FE_Diff2(1)=-10;
%         FE2(2)=3*FE2(2);
%         FE_Diff2(2)=4*FE_Diff2(2);
    end

    if E(end)<0.001 && E(end-1)>=0.001
        FE2(end)=10;
        FE_Diff2(end)=-10;
%         FE2(end-1)=3*FE2(end-1);
%         FE_Diff2(end-1)=4*FE_Diff2(end-1);
    end
%ÕâÀïµÄ³Ë3ÓÐÎÊÌâ

if abs(FE2)>1e8
    FE2=10;
end
FE2(FE2>1)=1;


if abs(FE_Diff2)>1e8
    FE_Diff2=-100;
end
FE_Diff2(abs(FE_Diff2)>0.1)=-0.1;
end

