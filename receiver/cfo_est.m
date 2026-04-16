function estimation = cfo_est(zc, received_zc)
    cfg = config();
    N = cfg.ZC.N;
    n = 0:N-1;
    ph = unwrap(angle(received_zc .* conj(zc)));
    p = polyfit(n, ph, 1);
    estimation = p(1) / (2*pi);
end