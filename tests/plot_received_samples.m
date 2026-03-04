cfg = config();
usrp = getUSRP('RX');

K = 2000;
buffer = complex(zeros(K,1));

constDiag = comm.ConstellationDiagram( ...
    'ShowReferenceConstellation', false, ...
    'XLimits', [-1.5 1.5], ...
    'YLimits', [-1.5 1.5]);

while true
    samples = usrp();

    if isempty(samples)
        continue;
    end
    
    if length(samples) >= K
        buffer = samples(end-K+1:end);
    else
        buffer = [buffer(length(samples)+1:end); samples];
    end
    
    constDiag(buffer);
    
    drawnow limitrate;
end