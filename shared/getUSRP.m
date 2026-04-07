%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% USRP setup / configuration %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Attempts to find a USRP and configures it according to parameters
function usrp = getUSRP(Mode, usrp)
    cfg = config();
% Function inputs:
%   <Mode> ~ Selects what task to configre the USRP for
%       'TX' ~ Configures the USRP for transmission
%       'RX' ~ Configures the USRP for reception
%   <CenterFreq> ~ Center frequency of the desired passband
%   <Gain> ~ Overall signal gain in the USRP data path
%   <MasterClockRate> ~ A/D and D/A clock rate (?sampling rate?)
%   <ClockSource> ~ Determines what reference clock should be used
%       'Internal' ~ Using the USRPs internal reference clock 
%       'External' ~ Using a 10 MHz reference clock on the REF-port


% Attempts to find a USRP

% If the connection was unsucessful
if ~contains('Success', usrp.Status)
    error(['Error connecting to the USRP: ' usrp.Status])

% If the connection was sucessful
else
    % Stores hardware information
    platform = usrp.Platform;
    serialNum = usrp.SerialNum;
    
    switch Mode
        % Configures USRP as a transmitter
        case 'TX'
            usrp = comm.SDRuTransmitter(...
                  'Platform',platform, ...
                  'SerialNum',serialNum, ...
                  'ChannelMapping',1, ...
                  'CenterFrequency',cfg.USRP.centerFrequency, ...
                  'ClockSource',cfg.USRP.tx.clockSource, ... 
                  'PPSSource', cfg.USRP.tx.PPSSource, ...
                  'Gain',cfg.USRP.tx.gain, ...
                  'MasterClockRate',cfg.USRP.tx.masterClockRate, ...
                  'InterpolationFactor', cfg.USRP.tx.interpolationFactor, ...
                  'TransportDataType',cfg.USRP.transportationDataType);
            
            
            % Confirmation message
            disp(['USRP configured for' Mode]);
        
        % Configures USRP as a reciever
        case 'RX'
            usrp = comm.SDRuReceiver(...
                  'Platform',platform, ...
                  'SerialNum',serialNum, ...
                  'ChannelMapping',1, ...
                  'CenterFrequency',cfg.USRP.centerFrequency, ...
                  'ClockSource',cfg.USRP.rx.clockSource, ...  
                  'PPSSource',cfg.USRP.rx.PPSSource, ...
                  'OutputDataType', 'single', ...
                  'Gain',cfg.USRP.rx.gain, ...
                  'MasterClockRate',cfg.USRP.rx.masterClockRate, ...
                  'DecimationFactor',cfg.USRP.rx.decimationFactor, ...
                  'SamplesPerFrame',cfg.USRP.rx.samplesPerFrame);

            % Confirmation message
            disp(['USRP configured for ' Mode]);

        otherwise
            % Error - incorrect mode
            error(['USRP found but could not configure for mode ' Mode])

    end
    
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Default values for the USRP setup file %  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 

%       ChannelMapping = 1
%       CenterFrequency = 2.45e9
%       LocalOscillatorOffset = 0
%       Gain = 8
%       PPSSource = 'Internal'
%       EnforceGPSTimeSync = 0
%       ClockSource = 'Internal'
%       MasterClockRate = 32e6
%       Interpolation/DecimationFactor = 512
%       EnableTimeTrigger = 0
%       TriggerTime = 5
%       EnableMIMIOCableSync = 0
%       TransportDataType = 'int16'
%       Transport/OutputDataType = 'int16'
%       SamplesPerFrame = 362 
%       EnableBurstMode = 0
%       NumFramesInBurst = 1


