function cfo_est = cfo_estimation(sc, N)
    r1 = sc(1:N);
    r2 = sc(N+1:2*N)
    P = mean(conj(r1) .* r2);
    cfo_est = angle(P) / (2*pi*N);
    
end