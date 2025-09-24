function [E_withRegen,T_real,T_sys,Fe,v,t,W,s,t_real,s_variables]=MPC_InnerIteration(F0,cur_pos,current_k,end_k,current_E,end_E,current_t,end_t,E_ref,t_ref,delta_E,delta_t,KZ_robust_Matrix,Z_Matrix)
%State：位置|速度|时间|力|真实时间|松弛变量z>1/v | 辅助变量W=max(Fe,0)
current_size=end_k-current_k+1;
%% CVX 求解器
clear FE_init FE_diff_init FE2_init FE2_init C Q Aeq beq A b lb ub

[FE_init,FE_diff_init]=NLFun1(E_ref);
[FE2_init,FE2_diff_init]=NLFun2(E_ref);
[Aeq,beq]=MatrixForMPCEquation(current_k,current_E,current_t,end_k,E_ref,FE_init,FE_diff_init,FE2_init,FE2_diff_init);
[L,U]=MatrixForMPCBoundaryConstraints(current_k,end_k,end_E,end_t,delta_t,delta_E,Z_Matrix);
[A,b]=MatrixForMPCInequation(current_k,end_k,E_ref,FE_init,FE_diff_init,FE2_init,FE2_diff_init,KZ_robust_Matrix);
[C,Q]=MatrixForMPCTargetFuction(current_k,end_k,F0,E_ref,t_ref);
total_size=5*current_size;
cvx_solver Mosek_3
cvx_begin quiet
    variables x(total_size)
    minimize(C*x+x'*Q*x)
    subject to
        Aeq*x==beq;
        A*x<=b;
        x>=L;
        x<=U;
        i=1:1:current_size;
        x(current_size*4+i) >=  inv_pos(pow_p(x(current_size+i).*2,0.5));
cvx_end
% 获取求解器输出
value=cvx_optval;
[E_withRegen,E_withoutRe,T_real,T_sys,State]=ExtractResults(x,current_size,cur_pos);
Fe=State(:,4);
v=State(:,2);
t=State(:,3);
W=State(:,7);
s=State(:,1);
t_real=State(:,5);
s_variables=State(:,6);
end