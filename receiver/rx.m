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
delay = sps*span;

preamble_symbols = getPreambleSamples(); 
preamble_samples = txFilter(preamble_symbols);

% Init receiver and usrp
serial = "31D68FF"; % Serial number of rx USRP
radios = findsdru();
rx_obj = [];
for i = 1:length(radios)
    if strcmp(radios(i).SerialNum, serial)
        disp("found radio");
        rx_obj = radios(i);
        break;
    end
end
if isempty(rx_obj)
    error("RX usrp not found...");
end

r = getUSRP("RX", rx_obj);

if cfg.USRP.rx.clockSource == "External"
    disp('Waiting for external clocksource alignment...');
    while(referenceLockedStatus(r) ~= 1)
        if referenceLockedStatus(r) == 1
            break
        end
    end
end

[samples, len, overflow] = r();
if overflow
    warning('Overflow occurred!');
end

    % If received valid samples
if len > 0
        disp("Data received")
        % Flow for processing samples
        % Get timing offset and extract information symbols
        offset = timingRecovery(samples, preamble_samples);
        % Get end of data frame
        endIdx = offset+cfg.USRP.rx.totalDataLength-1;
        % Extract the relevant samples for processing
        samples = samples(offset:endIdx);
        % Save data
        samples = rxFilter(samples); % Filter with MF.
        samples = samples(delay+1:end-delay);
        eyediagram(samples, sps);

        disp(len);
        % Downsample and remove delay
        samples = samples(1:sps:end);
        % Normalize samples to have magnitude 1. 
        samples = samples/(mean(abs(samples)));

        % Fix phase offset
        preamble_recovered = samples(1:cfg.DATA.preamble.length / log2(cfg.DATA.preamble.M));
        phase_offset = phaseRecovery(preamble_recovered, preamble_symbols);
        correctedSignal = samples * exp(-1j * (phase_offset));
        
        % Remove preamble
        correctedSignal = correctedSignal(cfg.DATA.preamble.length /log2(cfg.DATA.preamble.M) + 1:end);
     
        scatterplot(correctedSignal);
        title('Constellation of received signal');
        
        [bits, constellation] = symbolDecision(correctedSignal);
        fprintf("Received bits %f\n", length(bits));
        correctBits = getBits(cfg.DATA.seed, cfg.DATA.length);
        c = sum(correctBits' ~= bits);
        fprintf("BER: %f\n", c/length(bits))
        EVM = sqrt(sum(abs(correctedSignal - constellation).^2)) / sum(abs(constellation).^2)*100;
        fprintf("EVM: %f\n", EVM);
        %receiver.register(bits);
        release(r)
else
        disp("No samples received");
end
