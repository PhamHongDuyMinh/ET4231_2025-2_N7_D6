function [DV_new, NH_new, changed] = dvr_update(C, DV, NH, use_sh, use_pr)
% DVR_UPDATE  Thực hiện một bước cập nhật Bellman-Ford phân tán.
%
%   [DV_new, NH_new, changed] = dvr_update(C, DV, NH, use_sh, use_pr)
%
%   Nguyên lý:
%     Mỗi router i chạy công thức Bellman-Ford:
%       D_i(y) = min over v∈neighbors(i) { cost(i,v) + D_v(y) }
%
%     Tất cả router cập nhật đồng thời (synchronous) dựa trên DV cũ –
%     đây là cách mô phỏng đúng DVR: không router nào được dùng thông
%     tin mới tính trong cùng vòng lặp.
%
%   Split Horizon:
%     Router i KHÔNG dùng route từ neighbor v nếu next-hop đến dest
%     hiện tại của i chính là v (tránh quảng cáo ngược).
%
%   Poisoned Reverse:
%     Khi tính cost qua v đến dest, nếu NH(i,dest)==v thì coi
%     DV(v,dest) = Inf (v đã "đầu độc" ngược lại với i).
%     Kỹ thuật này mạnh hơn Split Horizon.
%
%   Input:
%     C       – ma trận chi phí n×n (Inf = không link)
%     DV      – bảng DV hiện tại n×n
%     NH      – bảng next-hop hiện tại n×n
%     use_sh  – logical, bật Split Horizon
%     use_pr  – logical, bật Poisoned Reverse (tự động bật use_sh)
%
%   Output:
%     DV_new  – bảng DV sau cập nhật
%     NH_new  – bảng next-hop sau cập nhật
%     changed – logical, true nếu có thay đổi (chưa hội tụ)

    if use_pr, use_sh = true; end

    n = size(C, 1);
    DV_new = DV;
    NH_new = NH;
    changed = false;

    for i = 1:n                    % mỗi router i
        for y = 1:n                % xét từng đích y
            if i == y, continue; end

            best_cost = DV(i, y);
            best_hop  = NH(i, y);

            for v = 1:n            % xét từng neighbor v của i
                if v == i, continue; end
                if isinf(C(i,v)), continue; end   % không phải neighbor

                % ── Split Horizon ──────────────────────────────────────
                % Bỏ qua route qua v nếu next-hop đến y đang là v
                if use_sh && ~use_pr
                    if NH(i,y) == v
                        continue;
                    end
                end

                % ── Poisoned Reverse ────────────────────────────────────
                % v sẽ quảng bá Inf cho dest y nếu v đang route qua i
                % (tức là NH(v,y) == i). Ta simulate điều này tại phía nhận.
                dv_v_y = DV(v, y);
                if use_pr && NH(v, y) == i
                    dv_v_y = Inf;
                end

                candidate = C(i,v) + dv_v_y;

                if candidate < best_cost
                    best_cost = candidate;
                    best_hop  = v;
                end
            end % v

            % Phát hiện thay đổi (so sánh cả cost lẫn next-hop)
            if best_cost ~= DV_new(i,y) || best_hop ~= NH_new(i,y)
                DV_new(i,y) = best_cost;
                NH_new(i,y) = best_hop;
                changed = true;
            end

        end % y
    end % i
end
