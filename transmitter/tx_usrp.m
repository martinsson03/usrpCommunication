usrp = getUSRP('TX');

t = (0:999)';                  % 1000 sample
tx_samples = sin(2*pi*t/10);   % sinus med 10 samples/ period

%använder 100MHz och gain=15. Då får vi ca 8 db ut som dämpas med 10 db.
%-2db till -5 dm i oscilloskopet. 
%oscilloskop intällningar
%  y axeln - +-[178]        - 100 mv/div
% x axeln 10 mikro sekunder - 2 mikro/div
 
% tx_samples = sign(sin(2*pi*t/10)); % Fyrkantsvåg
% tx_samples = ones(1000, 1); konstant dc

tx_samples = int16(tx_samples * (2^15 - 1)); % int 16

disp('Skickar sinuston...');

for i = 1:120000
    step(usrp, tx_samples);
end
release(usrp)