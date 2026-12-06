function [order, cost] = bestStopOrder(D)
%BESTSTOPORDER  Cheapest order of the stops with stop 1 fixed as the start.
%
%   [order, cost] = bestStopOrder(D)
%
%   D      n-by-n matrix, D(i,j) = cost of travelling from stop i to stop j
%          (Inf if unreachable). Entries into stop 1 are never used.
%   order  stop numbers in visiting order, order(1) = 1
%   cost   total cost of that order
%
%   Brute force over the (n-1)! orders of stops 2..n, at most 10 stops.
%   Ties go to the first order found.

n = size(D, 1);
if n < 2
	error("bestStopOrder:tooFewStops", "Need at least two stops.");
end
if n > 10
	error("bestStopOrder:tooMany", "%d stops give %d orders; the limit is 10 stops.", n, factorial(n - 1));
end

P = perms(2:n);
orders = [ones(size(P, 1), 1), P];
total = zeros(size(orders, 1), 1);
for k = 1:n - 1
	total = total + D(sub2ind([n n], orders(:, k), orders(:, k+1)));
end

[cost, bi] = min(total);
if ~isfinite(cost)
	error("bestStopOrder:noRoute", "No order of the stops is reachable.");
end
order = orders(bi, :);
end
