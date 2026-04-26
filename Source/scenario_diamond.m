function C = scenario_diamond()
% SCENARIO_DIAMOND  Hình thoi 4 node
%   0─(1)─1
%   |      \
%  (2)    (3)
%   |      /
%   2─(1)─3

    C = [0   1   2   Inf;
         1   0   Inf 3;
         2   Inf 0   1;
         Inf 3   1   0];
end
