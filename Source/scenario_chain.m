function C = scenario_chain()
% SCENARIO_CHAIN  Chuỗi thẳng 3 node: 0─(1)─1─(1)─2
    C = [0 1 Inf;
         1 0 1;
         Inf 1 0];
end
