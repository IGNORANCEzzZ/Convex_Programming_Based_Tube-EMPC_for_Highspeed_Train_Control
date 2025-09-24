function [A,b]=MatrixForEMPCInequation(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_set,delta_t_L,delta_t_U,KZ_robust_Matrix,Z_Matrix)
global NN;
global predicted_step_size;
global step_s;

global at2;
global bt2;
global ct;%km/h->m/s

global ad1;
global bd1;
global ad4;
global bd4;
%%
%x=[U;E;W;t;Z(s);v(s)]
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
A16=sparse(current_size,current_size);

A21=sparse(current_size,current_size);
A22=sparse(current_size,current_size);
A23=sparse(current_size,current_size);
A24=sparse(current_size,current_size);
A25=sparse(current_size,current_size);
A26=sparse(current_size,current_size);

A31=sparse(current_size,current_size);
A32=sparse(current_size,current_size);
A33=sparse(current_size,current_size);
A34=sparse(current_size,current_size);
A35=sparse(current_size,current_size);
A36=sparse(current_size,current_size);

A41=sparse(current_size,current_size);
A42=sparse(current_size,current_size);
A43=sparse(current_size,current_size);
A44=sparse(current_size,current_size);
A45=sparse(current_size,current_size);
A46=sparse(current_size,current_size);

A91=sparse(current_size,current_size);
A92=sparse(current_size,current_size);
A93=sparse(current_size,current_size);
A94=sparse(current_size,current_size);
A95=sparse(current_size,current_size);
A96=sparse(current_size,current_size);

A10_1=sparse(current_size,current_size);
A10_2=sparse(current_size,current_size);
A10_3=sparse(current_size,current_size);
A10_4=sparse(current_size,current_size);
A10_5=sparse(current_size,current_size);
A10_6=sparse(current_size,current_size);

A11_1=sparse(1,current_size);
A11_2=sparse(1,current_size);
A11_3=sparse(1,current_size);
A11_4=sparse(1,current_size);
A11_5=sparse(1,current_size);
A11_6=sparse(1,current_size);

A12_1=sparse(1,current_size);
A12_2=sparse(1,current_size);
A12_3=sparse(1,current_size);
A12_4=sparse(1,current_size);
A12_5=sparse(1,current_size);
A12_6=sparse(1,current_size);

b9=sparse(current_size,1);
b10=sparse(current_size,1);

b11=sparse(1,1);
b12=sparse(1,1);
B12=sparse(current_size,1);
[row,col,height]=size(Z_Matrix);
%% for循环填充元素
[row,col]=size(KZ_robust_Matrix);
%x=[U;E;W;t;Z(s);v(s)]
for i=1:1:current_size
    v_init=(2*E_init(i))^0.5*3.6;
    index=i;%适合在线可达集

    %f<=at2*v+bt2
    A11(i,i)=1;
    A16(i,i)=-at2;
    b1(i,1)=bt2-KZ_robust_Matrix(1,min(i,col));

    %f<=ct*z
    A21(i,i)=1;
    A25(i,i)=-ct;
    b2(i,1)=0-KZ_robust_Matrix(1,min(i,col));
 
    %f>=-ad1*v-bd1
    A31(i,i)=-1;
    A36(i,i)=-ad1;
    b3(i,1)=bd1-KZ_robust_Matrix(2,min(i,col));

    %f>=-ad4*v-bd4
    A41(i,i)=-1;
    A46(i,i)=-ad4;
    b4(i,1)=bd4-KZ_robust_Matrix(2,min(i,col));


    %9,10是关于W的约束
    %U-W<=0
    A91(i,i)=1;
    A93(i,i)=-1;

    %-W<=0
    A10_3(i,i)=-1;

    %11是松弛变量的时间上限约束；T_end（ds*z(s)求和）<=T_set+delta_t_U-current_t;
    if i==1 || i==current_size
        A11_5(1,i)=0.5*step_s;
    else
        A11_5(1,i)=step_s;
    end

    %12是序列线性化的时间下限约束 T_end>=Tset-delta
    if i==1 || i==current_size
        A12_2(1,i)=-0.5*step_s*FE2_diff_init(i);
        B12(i)=0.5*step_s*(FE2_init(i)-FE2_diff_init(i)*E_init(i));
    else
        A12_2(1,i)=-step_s*FE2_diff_init(i);
        B12(i)=step_s*(FE2_init(i)-FE2_diff_init(i)*E_init(i));
    end

end
b11(1,1)=T_set+delta_t_U-current_t;
b12(1,1)=-T_set+delta_t_L+current_t+sum(B12);


%x=[U;E;W;t;Z(s);v(s)]
%%

A=[
    A11 A12 A13 A14 A15 A16;
    A21 A22 A23 A24 A25 A26;
    A31 A32 A33 A34 A35 A36;
    A41 A42 A43 A44 A45 A46;
    A91 A92 A93 A94 A95 A96;
    A10_1 A10_2 A10_3 A10_4 A10_5 A10_6;

    A11_1 A11_2 A11_3 A11_4 A11_5 A11_6;
    A12_1 A12_2 A12_3 A12_4 A12_5 A12_6;
    ];

b=[
    b1;
    b2;
    b3;
    b4;
    b9;
    b10;
    
    b11;
    b12;
   ];

end

