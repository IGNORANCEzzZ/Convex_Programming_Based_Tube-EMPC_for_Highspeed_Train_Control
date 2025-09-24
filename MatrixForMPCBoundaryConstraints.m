function [L,U]=MatrixForMPCBoundaryConstraints(current_k,end_k,end_E,end_t,delta_t,delta_E,Z_Matrix)
global NN;
global predicted_step_size;%鏈?灏忛娴嬫闀?
global Fd_max;
global Ft_max;
global SpdLimit;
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
%%
current_size=end_k-current_k+1;
L1=sparse(current_size,1);
L2=sparse(current_size,1);
L3=sparse(current_size,1);
L4=sparse(current_size,1);

L5=sparse(current_size,1);

U1=sparse(current_size,1);
U2=sparse(current_size,1);
U3=sparse(current_size,1);
U4=sparse(current_size,1);

U5=sparse(current_size,1);

[Neu_Section,Neu_Section_index]=GetNeuralSection(current_k,end_k);
[row,col,height]=size(Z_Matrix);
for i=current_k:1:end_k
    z=i-current_k+1;%从1开始
    index=i-current_k+1;%适合在线可达集合
%     index=1;%适合最小鲁棒不变集
    L1(z,1)=-Fd_max;
    U1(z,1)=Ft_max;
    %无约束
%     L2(z,1)=0;
%     U2(z,1)=inf;

    %限速约束
    if z==1 || z==end_k-current_k+1
        L2(z,1)=0;
        U2(z,1)=0.5*(SpdLimit(i)/3.6)^2;
    else
        L2(z,1)=0-Z_Matrix(2,1,min(index,height));
        U2(z,1)=0.5*(SpdLimit(i)/3.6)^2-Z_Matrix(1,1,min(index,height));
    end
    %如果是用gurobi，那么这里要用inf和-inf，如果用1e8会显示是suboptimal；但是如果是cvx这里反而不能用inf
%     L3(z,1)=-inf;
%     U3(z,1)=inf;
%     L4(z,1)=-inf;
%     U4(z,1)=inf;

    L3(z,1)=-eps;
    U3(z,1)=1000;
    L4(z,1)=-eps;
    U4(z,1)=end_t*3;

    L5(z,1)=0;
    U5(z,1)=10000;
end
%端点速度约束
L2(1,1)=0;
L2(current_size,1)=end_E - delta_E;
U2(current_size,1)=end_E + delta_E;
L4(current_size,1)=end_t - delta_t;
U4(current_size,1)=end_t + delta_t;
%端点时间约束，利用delta_t放大
%% 分相约束
[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        L3((Neu_Section_index(i,1)-current_k+1):(Neu_Section_index(i,2)-current_k+1),1)=0;
        U3((Neu_Section_index(i,1)-current_k+1):(Neu_Section_index(i,2)-current_k+1),1)=0;
    end
end

L=[L1;L2;L3;L4;L5];
U=[U1;U2;U3;U4;U5];
end