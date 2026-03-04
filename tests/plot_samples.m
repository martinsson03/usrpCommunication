cfg = config();
usrp = getUSRP('RX');

K = 2000;
buffer = complex(zeros(K,1));

constDiag = comm.ConstellationDiagram( ...
    'ShowReferenceConstellation', false, ...
    'XLimits', [-1.5 1.5], ...
    'YLimits', [-1.5 1.5]);

samples = usrp();
fprintf("Received %i samples\n", length(samples));
    
    
constDiag(samples);
release(usrp);
drawnow limitrate;
