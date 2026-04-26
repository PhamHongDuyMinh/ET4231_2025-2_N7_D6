function C = scenario_6node()
% SCENARIO_6NODE  Mạng 6 node – mô phỏng thực tế hơn
%   0─(1)─1─(2)─2
%   |              \
%  (3)            (4)
%   |              \
%   3─(2)─4─(1)─5

    n = 6;
    C = inf(n);
    for i = 1:n, C(i,i) = 0; end

    C(1,2)=1; C(2,1)=1;
    C(2,3)=2; C(3,2)=2;
    C(3,6)=4; C(6,3)=4;
    C(6,5)=1; C(5,6)=1;
    C(5,4)=2; C(4,5)=2;
    C(4,1)=3; C(1,4)=3;
    C(2,5)=6; C(5,2)=6;   % shortcut
    C(1,6)=10; C(6,1)=10; % link dự phòng đắt
end
