function zc = getZCsymbols()
    % Get zadoff-chu parameters from config 
    cfg = config();
    N = cfg.ZC.N;
    u = cfg.ZC.u;

    n = 0:N-1;
    
    if mod(N,2) == 0
        % Even length version
        zc = exp(-1j * 2*pi*u*n.^2 / (2*N));
    else
        % Odd length version
        zc = exp(-1j * pi*u*n.*(n+1) / N);
    end
    zc = zc(:);
end