function [E_withRegen,E_withoutRe,T_real,T_sys,State]=SCP_InnerIteration(Iter_max,current_k,end_k,current_E,current_t,end_E,T_sect,E_init,cur_pos,F0,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix)
iter=1;
current_size=end_k-current_k+1;

TrustRegion=E_init.*0.2;

while(iter<=Iter_max)
    tic
    [fval,x,result]=GurobiSolve(current_k,end_k,current_E,current_t,end_E,T_sect,E_init,TrustRegion,F0,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix);
    toc
    E=x(1+current_size:current_size*2,1);  
    E_init=E;
    iter=iter+1;
end
[E_withRegen,E_withoutRe,T_real,T_sys,State]=ExtractResults(x,current_size,cur_pos);
end