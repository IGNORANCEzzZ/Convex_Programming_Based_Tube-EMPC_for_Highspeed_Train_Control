function [A,b]=MatrixForMPCInequation(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,KZ_robust_Matrix)
global at1;
global bt1;
global at2;
global bt2;
%鍙嶆瘮渚嬫洸绾块儴鍒唂t=Ct/v
global ct;%km/h->m/s

%鍒跺姩鐗规?э紝鍗曚綅KN
%鐩寸嚎閮ㄥ垎fd=a*v+b
global ad1;
global bd1;

global ad2;
global bd2;

global ad3;
global bd3;

global ad4;
global bd4;

global ad5;
global bd5;

global NN;
global predicted_step_size;
global Ft_max;


%%
%x=[U;E;W;t;Z(s)]
%z(s)>=1/sqrt(2*E)
%% index鐨勯槻鎶?
if current_k<1
    current_k=1;
elseif current_k>NN-1
    current_k=NN-1;
end
if end_k<=current_k
    end_k=current_k+predicted_step_size;
end
if end_k<1
    end_k=1;
elseif end_k>NN
    end_k=NN;
end
current_size=end_k-current_k+1;
%% 妫?鏌ヨ緭鍏ョ殑闀垮害鏄惁绗﹀悎
[row1,col1]=size(E_init);
[row2,col2]=size(FE_init);
[row3,col3]=size(FE_diff_init);
[row4,col4]=size(FE2_init);
[row5,col5]=size(FE2_diff_init);
if col1~=current_size && row1~=current_size
    disp('the length of E_init not equal current_size')
    sprintf('the length of row1= %d',row2)
    sprintf('the length of col1= %d',col1)
    sprintf('the length of current_size= %d',current_size)
end
if col2~=current_size && row2~=current_size
    disp('the length of FE_init not equal current_size')
end
if col3~=current_size && row3~=current_size
    disp('the length of FE_diff_init not equal current_size')
end
if col4~=current_size && row4~=current_size
    disp('the length of FE2_init not equal current_size')
end
if col5~=current_size && row5~=current_size
    disp('the length of FE2_diff_init not equal current_size')
end

%%

A11=sparse(current_size,current_size);
A12=sparse(current_size,current_size);
A13=sparse(current_size,current_size);
A14=sparse(current_size,current_size);
A15=sparse(current_size,current_size);

A21=sparse(current_size,current_size);
A22=sparse(current_size,current_size);
A23=sparse(current_size,current_size);
A24=sparse(current_size,current_size);
A25=sparse(current_size,current_size);

A31=sparse(current_size,current_size);
A32=sparse(current_size,current_size);
A33=sparse(current_size,current_size);
A34=sparse(current_size,current_size);
A35=sparse(current_size,current_size);

A41=sparse(current_size,current_size);
A42=sparse(current_size,current_size);
A43=sparse(current_size,current_size);
A44=sparse(current_size,current_size);
A45=sparse(current_size,current_size);

A51=sparse(current_size,current_size);
A52=sparse(current_size,current_size);
A53=sparse(current_size,current_size);
A54=sparse(current_size,current_size);
A55=sparse(current_size,current_size);

A61=sparse(current_size,current_size);
A62=sparse(current_size,current_size);
A63=sparse(current_size,current_size);
A64=sparse(current_size,current_size);
A65=sparse(current_size,current_size);

A71=sparse(current_size,current_size);
A72=sparse(current_size,current_size);
A73=sparse(current_size,current_size);
A74=sparse(current_size,current_size);
A75=sparse(current_size,current_size);

A81=sparse(current_size,current_size);
A82=sparse(current_size,current_size);
A83=sparse(current_size,current_size);
A84=sparse(current_size,current_size);
A85=sparse(current_size,current_size);

A91=sparse(current_size,current_size);
A92=sparse(current_size,current_size);
A93=sparse(current_size,current_size);
A94=sparse(current_size,current_size);
A95=sparse(current_size,current_size);

A10_1=sparse(current_size,current_size);
A10_2=sparse(current_size,current_size);
A10_3=sparse(current_size,current_size);
A10_4=sparse(current_size,current_size);
A10_5=sparse(current_size,current_size);

b1=sparse(current_size,1);
b2=sparse(current_size,1);
b3=sparse(current_size,1);
b4=sparse(current_size,1);
b5=sparse(current_size,1);
b6=sparse(current_size,1);
b7=sparse(current_size,1);
b8=sparse(current_size,1);
b9=sparse(current_size,1);
b10=sparse(current_size,1);

%% 鍙傛暟鍑嗗

AF1=at1*FE_diff_init;
BF1=-at1*E_init.*FE_diff_init+at1*FE_init+bt1;

AF2=at2*FE_diff_init;
BF2=-at2*E_init.*FE_diff_init+at2*FE_init+bt2;

CF=ct*FE2_diff_init;
BC=-ct*E_init.*FE2_diff_init+ct*FE2_init;
%这个是0出现在分母中出现的bug,这个地方出了好几次bug
if BC(1)==0
    BC(1)=Ft_max;
end

AB1=ad1*FE_diff_init;
BB1=-ad1*E_init.*FE_diff_init+ad1*FE_init+bd1;

AB2=ad2*FE_diff_init;
BB2=-ad2*E_init.*FE_diff_init+ad2*FE_init+bd2;

AB3=ad3*FE_diff_init;
BB3=-ad3*E_init.*FE_diff_init+ad3*FE_init+bd3;

AB4=ad4*FE_diff_init;
BB4=-ad4*E_init.*FE_diff_init+ad4*FE_init+bd4;

AB5=ad5*FE_diff_init;
BB5=-ad5*E_init.*FE_diff_init+ad5*FE_init+bd5;

%% for循环填充元素
[row,col]=size(KZ_robust_Matrix);

for i=1:1:current_size
    v_init=(2*E_init(i))^0.5*3.6;
    index=i;%适合在线可达集
%     index=i+current_k-1;
    if v_init<=0
        A11(i,i)=1;
        A12(i,i)=-AF1(i);
        b1(i,1)=BF1(i)-KZ_robust_Matrix(1,min(index,col));
    end

    if v_init>0 && v_init<145
        A21(i,i)=1;
        A22(i,i)=-AF2(i);
        b2(i,1)=BF2(i)-KZ_robust_Matrix(1,min(index,col));
    end

    if v_init>=145 &&v_init<=350
        A31(i,i)=1;
        A32(i,i)=-CF(i);
        b3(i,1)=BC(i)-KZ_robust_Matrix(1,min(index,col));
    end

    if v_init>=0 && v_init<=70
        A41(i,i)=-1;
        A42(i,i)=-AB1(i);
        b4(i,1)=BB1(i)-KZ_robust_Matrix(2,min(index,col));
    end
    if v_init>70 && v_init<=80
        A51(i,i)=-1;
        A52(i,i)=-AB2(i);
        b5(i,1)=BB2(i)-KZ_robust_Matrix(2,min(index,col));
    end
    if v_init>80 && v_init<=118
        A61(i,i)=-1;
        A62(i,i)=-AB3(i);
        b6(i,1)=BB3(i)-KZ_robust_Matrix(2,min(index,col));
    end

    if v_init>118 && v_init<=350
        A71(i,i)=-1;
        A72(i,i)=-AB4(i);
        b7(i,1)=BB4(i)-KZ_robust_Matrix(2,min(index,col));
    end

    if v_init>350 && v_init<=400
        A81(i,i)=-1;
        A82(i,i)=-AB5(i);
        b8(i,1)=BB5(i)-KZ_robust_Matrix(2,min(index,col));
    end

    %9,10是关于W的约束
    %U-W<=0
    %-W<=0
    A91(i,i)=1;
    A93(i,i)=-1;
    A10_3(i,i)=-1;

end

%x=[Fe;E;W;t;Z]
%%

A=[
    A11 A12 A13 A14 A15 ;
    A21 A22 A23 A24 A25 ;
    A31 A32 A33 A34 A35 ;
% 
    A41 A42 A43 A44 A45 ;
    A51 A52 A53 A54 A55 ;
    A61 A62 A63 A64 A65 ;
    A71 A72 A73 A74 A75 ;
    A81 A82 A83 A84 A85 ;

    A91 A92 A93 A94 A95 ;
    A10_1 A10_2 A10_3 A10_4 A10_5 ;
    ];

b=[
    b1;
    b2;
    b3;
% 
    b4;
    b5;
    b6;
    b7;
    b8;

    b9;
    b10;
   ];

end

