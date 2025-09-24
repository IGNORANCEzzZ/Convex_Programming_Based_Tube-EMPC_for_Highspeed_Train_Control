function [L,U]=MatrixForEMPCBoundaryConstraints(current_k,end_k,end_E,T_set,E_init,TrustRegion,delta_t,delta_E,Z_Matrix)
global NN;
global predicted_step_size;%鏈?灏忛娴嬫闀?
global Fd_max;
global Ft_max;
global delta_T;
global pro_v;
global SpdLimit;
%% index鐨勯槻鎶?
%x=[U;E;W;t;Z(s)]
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
L6=sparse(current_size,1);

U1=sparse(current_size,1);
U2=sparse(current_size,1);
U3=sparse(current_size,1);
U4=sparse(current_size,1);
U5=sparse(current_size,1);
U6=sparse(current_size,1);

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
    %Z_Matrix
    %第三列中，i表示第i步不变集
    %第2列中1表示动能维度x1，2表示时间维度x2
    %第1列中，1表示上顶点，2表示下顶点
    if z==1 || z==end_k-current_k+1
        L2(z,1)=0;
        U2(z,1)=0.5*((SpdLimit(i))/3.6)^2;
    else
        L2(z,1)=0-Z_Matrix(2,1,min(index,height));
        U2(z,1)=0.5*((SpdLimit(i))/3.6)^2-Z_Matrix(1,1,min(index,height));
    end
%     L2(z,1)=4.723052508637011;
%     U2(z,1)=4.667499169714139e+03;

    %最大能力约束
%     L2(z,1)=0.1;%防止中间停车
%     U2(z,1)=0.5*(pro_v(1,i))^2;

    %信赖域约束(是否要和最大能力曲线比大小，有待商榷)
%     L2(z,1)=max((-TrustRegion(z)+E_init(z)),0);
%     U2(z,1)=min((TrustRegion(z)+E_init(z)),0.5*(pro_v(1,i))^2);

    %第二种信赖域约束——和割线配合的
%     if z==1
%         L2(z,1)=max(min(E_init(z),E_init(min(z+1,current_size))),0);
%         U2(z,1)=min(max(E_init(z),E_init(min(z+1,current_size))),0.5*(pro_v(1,i))^2);
%     elseif z==current_size
%         L2(z,1)=max(min(E_init(max(z-1,1)),E_init(z)),0);
%         U2(z,1)=min(max(E_init(max(z-1,1)),E_init(z)),0.5*(pro_v(1,i))^2);
%     else
%         L2(z,1)=max(min(E_init(max(z-1,1)),E_init(min(z+1,current_size))),0);
%         U2(z,1)=min(max(E_init(max(z-1,1)),E_init(min(z+1,current_size))),0.5*(pro_v(1,i))^2);
%     end
    %如果是用gurobi，那么这里要用inf和-inf，如果用1e8会显示是suboptimal；但是如果是cvx这里反而不能用inf
%     L3(z,1)=-inf;
%     U3(z,1)=inf;
%     L4(z,1)=-inf;
%     U4(z,1)=inf;

    L3(z,1)=-10;
    U3(z,1)=1000;
    L4(z,1)=-10;
    U4(z,1)=T_set*3;

    L5(z,1)=0;
    U5(z,1)=10000;

    L6(z,1)=0;
    U6(z,1)=350/3.6;
end
%端点速度约束
L2(1,1)=0;
L2(current_size,1)=end_E;
U2(current_size,1)=end_E + delta_E;

%端点时间约束，利用delta_t放大
%% 分相约束
%x=[U;E;W;t;Z(s)]
[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        L3((Neu_Section_index(i,1)-current_k+1):(Neu_Section_index(i,2)-current_k+1),1)=0;
        U3((Neu_Section_index(i,1)-current_k+1):(Neu_Section_index(i,2)-current_k+1),1)=0;
    end
end

L=[L1;L2;L3;L4;L5;L6];
U=[U1;U2;U3;U4;U5;U6];
end