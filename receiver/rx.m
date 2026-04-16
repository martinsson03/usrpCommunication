% Base script for the RX-side
% Device ID 0
% Device Address:
%     serial: 31D68FF
%     name: B205i
%     product: B205mini
%     type: b200


clear;
cfg = config();
sps = cfg.USRP.samplesPerSymbol;
span = cfg.FILTER.span;
delay = cfg.FILTER.delay;

load('bits.mat'); % Load transmitted bits
load('symbols.mat'); % Load transmitted constellation

retransmissions = 1; % Set retransmission
enableScatterPlot = true;

% Barker
barker = getPreambleSamples();
barkerFiltered = txFilter(barker);

% Zadoff chu
zc = getZCsymbols();

% Init receiver and usrp
serial = "31D68FF"; % Serial number of rx USRP
usrp = findsdru();  
for i = 1:length(usrp)
    if strcmp(usrp(i).SerialNum, serial)
        disp("found radio");
        usrp = usrp(i);
        break;
    end
end
r = getUSRP("RX", usrp);

if cfg.USRP.rx.clockSource == "External"
    disp('Waiting for external clocksource alignment...');
    while(referenceLockedStatus(r) ~= 1)
        if referenceLockedStatus(r) == 1
            break
        end
    end
end

for i=1:retransmissions
    received = false;
    while ~received
        [samples, len, overflow] = r();
        if overflow
            warning('Overflow occurred!');
        end
        
        % If received valid samples
        if len > 0
                disp("Data received");
                % Flow for processing samples
                % Get timing offset and extract information symbols
                [max_corr, offset] = timingRecovery(samples, barkerFiltered); % Estimate STO
    
                endIdx = offset+cfg.USRP.rx.totalDataLength+length(zc)*sps-1; % Get end of data frame
                if endIdx <= length(samples)
                    received = true;
                    % Extract the relevant samples for processing
                    samples = samples(offset:endIdx);
                    % Save data
                    %save('data/samples_wireless1.mat', 'samples');
                    samples = rxFilter(samples); % Filter with MF.
                    samples = samples(delay+1:end-delay);
                    %eyediagram(samples, sps);
            
                    disp(len);
                    % Downsample and remove delay
                    samples = samples(1:sps:end);
                    % Normalize samples to have magnitude 1. 
                    samples = samples/(mean(abs(samples)));
                    
                    % CFO estimation
                    % Extract zc preamble
                    start_zc = length(barker)+1;
                    end_zc = start_zc+length(zc)-1;
                    received_zc = samples(start_zc:end_zc);
                    received_zc = received_zc(:);
                    % Estimate CFO
                    cfo = cfo_est(zc, received_zc);
                     
                    % Apply CFO recovery
                    N_samples = length(samples);
                    n_samples = (0:N_samples-1).';
                    samples = samples(:);
                    cfo_fixed = samples .* exp(-1j*2*pi*cfo*n_samples);

                    % Fix phase offset
                    barker_recovered = cfo_fixed(1:length(barker)); % Extract received preamble
                    phase_offset = phaseRecovery(barker_recovered, barker);
                    correctedSignal = cfo_fixed(length(barker)+length(zc)+1:end) * exp(-1j * (phase_offset));
                    if enableScatterPlot
                        scatterplot(correctedSignal);
                        title('Constellation of received signal');
                    end
                    
                    bits = symbolDecision(correctedSignal);
                    fprintf("Received bits %f\n", length(bits));
                    c = sum(information' ~= bits);
                    fprintf("BER: %f\n", c/length(bits))
                    EVM = rms(correctedSignal-informationSymbols) / rms(informationSymbols)*100;
                    fprintf("EVM: %f%%\n", EVM);
                end
                %receiver.register(bits);
        else
            disp("No samples received");
        end
    end
end
release(r)
