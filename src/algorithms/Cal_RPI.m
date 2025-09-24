function [RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_RPI(StepNum,current_k,end_k,E_init,current_error)
%% 标准的在线可达集
% Z1=W;Z2=W+(A+BK)W;Z3=W+(A+BK)W
global Y;%回转质量系数
global M;
global basic_a
global basic_b;
global basic_c
global g;
global step_s;

current_size=end_k-current_k+1;
if StepNum>current_size-1
    StepNum=current_size-1;
end

%初值
[FE_init,FE_diff_init]=NLFun1(E_init);
[FE2_init,FE2_diff_init]=NLFun2(E_init);

Dk=0.5*step_s*FE2_diff_init(1:StepNum);
maxNum=max(abs(Dk));
W_vertex=[-41.08*step_s/(M*(1+Y)),-41.08*step_s/(M*(1+Y))*maxNum;-41.08*step_s/(M*(1+Y)),41.08*step_s/(M*(1+Y))*maxNum;41.08*step_s/(M*(1+Y)),-41.08*step_s/(M*(1+Y))*maxNum;41.08*step_s/(M*(1+Y)),41.08*step_s/(M*(1+Y))*maxNum];
W = Polyhedron(W_vertex);

ak=1-step_s*(2*basic_c*g*10^-3+basic_b*g*10^-3*FE_diff_init)/(1+Y);
bk=step_s/(M*(1+Y));

dk=0.5*step_s*FE2_diff_init;
ek=0.5*step_s*(FE2_init-FE2_diff_init.*E_init);

K=cell(1,StepNum);
K_Matrix=zeros(StepNum,2);

RPI=cell(1,StepNum+1);
Z_Matrix=zeros(2,2,StepNum+1);

A_cl=1;
Z=W;

RPI{1,1}=W;
%第三列中，i表示第i步不变集
%第2列中1表示动能维度x1，2表示时间维度x2
%第1列中，1表示上顶点，2表示下顶点
Z_Matrix(1,1,1)=max(Z.V(:,1));
Z_Matrix(2,1,1)=min(Z.V(:,1));
Z_Matrix(1,2,1)=max(Z.V(:,2));
Z_Matrix(2,2,1)=min(Z.V(:,2));

KZ_robust=cell(1,StepNum);
KZ_robust_Matrix=zeros(2,StepNum);
%Z=W+(A+BK)W+(A+BK)^2*W
%kZ={}
for i=1:1:StepNum
    A=[ak(max(2,i)) 0;dk(max(2,i))+dk(min(i+1,current_size))*ak(max(i,2)) 1];
    B=[bk;dk(min(i+1,current_size))*bk];
    [k_tmp, P] = dlqr(A, B, [1 0;0 1], 10);
    k=-k_tmp;

    K_Matrix(i,:)=k;
    K{i}=k;
    %     disp(eig(A+B*k));
    A_cl=A_cl*(A+B*k);
    Z=Z+A_cl*W;

    %在线可达集
    RPI{1,i+1}=Z;
    Z_Matrix(1,1,i+1)=max(Z.V(:,1));
    Z_Matrix(2,1,i+1)=min(Z.V(:,1));
    Z_Matrix(1,2,i+1)=max(Z.V(:,2));
    Z_Matrix(2,2,i+1)=min(Z.V(:,2));

        if i==1
            KZ_robust{i}=(k)*RPI{1,i};
            KZ_robust_Matrix(1,i)=max(KZ_robust{i}.b(1,1),max(0,(k)*current_error));
            KZ_robust_Matrix(2,i)=max(KZ_robust{i}.b(2,1),-min(0,(k)*current_error));

%             KZ_robust_Matrix(1,i)=max(0,(k)*current_error);
%             KZ_robust_Matrix(2,i)=-min(0,(k)*current_error);
        else
            KZ_robust{i}=(k)*RPI{1,i};
            KZ_robust_Matrix(1,i)=KZ_robust{i}.b(1,1);
            KZ_robust_Matrix(2,i)=KZ_robust{i}.b(2,1);
        end

%     KZ_robust{i}=(k)*RPI{1,i};
%     KZ_robust_Matrix(1,i)=KZ_robust{i}.b(1,1);
%     KZ_robust_Matrix(2,i)=KZ_robust{i}.b(2,1);

end


% % % 计算状态量原可行集
% % delta_t=5;
% % Xc_vertex=[0.5*(348/3.6)^2,0 ; 0.5*(348/3.6)^2,(T_set+delta_t) ; 0,(T_set+delta_t) ; 0,0] ;
% % Xc = Polyhedron(Xc_vertex);
% % figure(3);
% % plot(Xc);
% % %计算状态量容许集
% % X_robust = Xc - Z;%对于每个维度而言，最大值减去Z中同样那个维度的最大正值；最小值加上Z中同样那个维度的最小负值
% % figure(4)
% % plot(X_robust)
end