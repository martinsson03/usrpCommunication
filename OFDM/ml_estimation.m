function ml_est = ml_estimation(r, s, N)
    eps_range = linspace(-0.05, 0.05, 10000);

    L = length(s);
    metric = zeros(size(eps_range));

    for k = 1:length(eps_range)
        eps = eps_range(k);

        n = (0:L-1).';   
        rot = exp(-1j*2*pi*eps*n);

        metric(k) = abs(sum(r(1:L) .* conj(s) .* rot));
    end

    [~, idx] = max(metric);
    ml_est = eps_range(idx);
end