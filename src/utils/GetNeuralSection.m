function [Neu_Section,Neu_Section_index]=GetNeuralSection(current_k,end_k)
%Neu_Section:输出的是相对于起点站和终点站的index
global start_pos;
global end_pos;
global step_s;
global NN;
global Neutral;
global predicted_step_size;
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
[nue_number,~]=size(Neutral);
neu_sections=[zeros(nue_number,1) zeros(nue_number,1)];
for i=1:1:nue_number
    neu_sections(i,1)=Neutral(i,1)-Neutral(i,2)/2;
    neu_sections(i,2)=Neutral(i,1)+Neutral(i,2)/2;
end

if end_pos>start_pos%下行
    calc_start=start_pos+step_s*(current_k-1);%仿真起点，不是起点站
    calc_end=start_pos+step_s*(end_k-1);
    index=0;
    index_mat=[];
    for i=1:1:nue_number
        if neu_sections(i,1)<calc_start &&  neu_sections(i,2)<=calc_start
            index=index+1;
            index_mat(1,index)=i;
        elseif neu_sections(i,1)<calc_start &&  neu_sections(i,2)>calc_start  && neu_sections(i,2)<=calc_end
            neu_sections(i,1)=calc_start;
        elseif neu_sections(i,1)>=calc_start &&  neu_sections(i,2)<=calc_end
            
        elseif  neu_sections(i,1)>=calc_start && neu_sections(i,1)<calc_end &&  neu_sections(i,2)>calc_end
             neu_sections(i,2)=calc_end;
        elseif neu_sections(i,1)>=calc_end &&  neu_sections(i,2)>calc_end
            index=index+1;
            index_mat(1,index)=i;
        else
            
        end
    end
    neu_sections(index_mat,:)=[];
    neu_Section_index=(neu_sections-start_pos)./step_s+1;
else%上行
    calc_start=start_pos-step_s*(current_k-1);%仿真起点，不是起点站
    calc_end=start_pos-step_s*(end_k-1);
    index=0;
    index_mat=[];
    for i=1:1:nue_number
        if neu_sections(i,1)>calc_start &&  neu_sections(i,2)>=calc_start
            index=index+1;
            index_mat(1,index)=i;
        elseif neu_sections(i,1)>calc_start &&  neu_sections(i,2)<calc_start  && neu_sections(i,2)>=calc_end
            neu_sections(i,1)=calc_start;
        elseif neu_sections(i,1)<=calc_start &&  neu_sections(i,2)>=calc_end
            
        elseif  neu_sections(i,1)<=calc_start && neu_sections(i,1)>calc_end &&  neu_sections(i,2)<calc_end
            neu_sections(i,2)=calc_end;
        elseif neu_sections(i,1)<=calc_end &&  neu_sections(i,2)<calc_end
            index=index+1;
            index_mat(1,index)=i;
        else
            
        end
    end
    neu_sections(index_mat,:)=[];
    neu_Section_index=(start_pos-neu_sections)./step_s+1;
end
Neu_Section=neu_sections;
Neu_Section_index(:,1)=floor(neu_Section_index(:,1));
Neu_Section_index(:,2)=ceil(neu_Section_index(:,2));
end