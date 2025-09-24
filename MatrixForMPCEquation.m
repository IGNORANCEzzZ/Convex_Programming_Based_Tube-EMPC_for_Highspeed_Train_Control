function [Aeq,beq]=MatrixForMPCEquation(current_k,current_E,current_t,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init)
global g;
global Y;
global M;
global step_s;
global predicted_step_size;
global NN;
global wj;
global basic_a
global basic_b;
global basic_c

%%
%x=[U;E;W;t;Z(s)]
%z(s)>=1/sqrt(2*E)
%% index的防护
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
%% 检查输入的长度是否符合
[row1,col1]=size(E_init);
[row2,col2]=size(FE_init);
[row3,col3]=size(FE_diff_init);
[row4,col4]=size(FE2_init);
[row5,col5]=size(FE2_diff_init);
if col1~=current_size && row1~=current_size
    disp('the length of E_init not equal current_size')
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
%% 初始化矩阵元素
Aeq1_1=sparse(current_size,current_size);
Aeq1_2=sparse(current_size,current_size);
Aeq1_3=sparse(current_size,current_size);
Aeq1_4=sparse(current_size,current_size);
Aeq1_5=sparse(current_size,current_size);%5.1

Aeq2_1=sparse(current_size,current_size);
Aeq2_2=sparse(current_size,current_size);
Aeq2_3=sparse(current_size,current_size);
Aeq2_4=sparse(current_size,current_size);
Aeq2_5=sparse(current_size,current_size);

beq1=sparse(current_size,1);
beq2=sparse(current_size,1);
%% 参数准备
Ak=step_s/(M*(1+Y));
Bk=1-step_s*(2*basic_c*g*10^-3+basic_b*g*10^-3*FE_diff_init)/(1+Y);
Ck=step_s/(1+Y)*(basic_b*g*10^-3*(FE_diff_init.*E_init-FE_init));
Ck2=step_s/(1+Y)*(-g*10^-3*(basic_a+wj));

% 和时间递推有关 
Dk=0.5*step_s*FE2_diff_init;
Ek=0.5*step_s*(FE2_init-FE2_diff_init.*E_init);
%% 矩阵填充
%能量（速度）递推矩阵
% Aeq1_2(logical(eye(size(Aeq1_2))))=1;
% Aeq1_1(diag(ones(size(Aeq1_1,1)-1,1),-1)>0)=-Ak;
% Aeq1_2(diag(ones(size(Aeq1_2,1)-1,1),-1)>0)=-Bk(1:end-1);
% beq1(2:end,1)=Ck(1:end-1)+Ck2(current_k:end_k-1);
% beq1(1,1)=current_E;

for i=current_k:1:end_k
    z=i-current_k+1;
    Aeq1_2(z,z)=1;
    if z==1
        beq1(z,1)=current_E;
    end
    if z>1   
       Aeq1_1(z,z-1)=-Ak;
       Aeq1_2(z,z-1)=-Bk(z-1);
       beq1(z,1)=Ck(z-1)+Ck2(i-1);
    end  
%时间递推矩阵-凸松弛
    Aeq2_4(z,z)=1;
    if z==1
        beq2(z,1)=current_t;
    end
    if z>1
        Aeq2_4(z,z)=1;
        Aeq2_4(z,z-1)=-1;
        Aeq2_5(z,z-1)=-0.5*step_s;
        Aeq2_5(z,z)=-0.5*step_s;
    end
end

%时间递推矩阵-序列线性化

% Aeq2_4(logical(eye(size(Aeq2_4))))=1;
% Aeq2_4(diag(ones(size(Aeq2_4,1)-1,1),-1)>0)=-1;
% 
% Aeq2_2(logical(eye(size(Aeq2_2))))=-Dk;
% Aeq2_2(1,1)=0;
% Aeq2_2(diag(ones(size(Aeq2_2,1)-1,1),-1)>0)=-Dk(1:end-1);
% beq2(2:end,1)=Ek(1:end-1)+Ek(2:end);
% beq2(1,1)=current_t;
% 
% for i=current_k:1:end_k
%     z=i-current_k+1;
%     Aeq2_4(z,z)=1;
%     if z==1
%         beq2(z,1)=current_t;
%     end
%     if z>1
%         if Dk(z-1)==0 && Dk(z)~=0
%             Aeq2_2(z,z)=-Dk(z)*4;
%             Aeq2_2(z,z-1)=-Dk(z-1);
%         elseif Dk(z-1)~=0 && Dk(z)==0
%             Aeq2_2(z,z)=-Dk(z);
%             Aeq2_2(z,z-1)=-Dk(z-1)*4;
%         else
%             Aeq2_2(z,z)=-Dk(z);
%             Aeq2_2(z,z-1)=-Dk(z-1);
%         end
%         Aeq2_4(z,z)=1;
%         Aeq2_4(z,z-1)=-1;
%         if Ek(z-1)==0 && Ek(z)~=0
%             beq2(z,1)=Ek(z-1)+Ek(z)*4;
%         elseif Ek(z-1)~=0 && Ek(z)==0
%             beq2(z,1)=Ek(z-1)*4+Ek(z);
%         else
%             beq2(z,1)=Ek(z-1)+Ek(z);
%         end
%     end
% end


Aeq=[Aeq1_1 Aeq1_2 Aeq1_3 Aeq1_4 Aeq1_5; Aeq2_1 Aeq2_2 Aeq2_3 Aeq2_4 Aeq2_5];
beq=[beq1;beq2];
end