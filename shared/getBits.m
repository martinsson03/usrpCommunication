% This is a function for generating a bitstream. It will be used at the tx
% to generate data to send and at the rx to error check the data which has
% been sent. You supply a seed for making the rx and tx generate the same
% data. Its a simulation of a LFSR

% To use it, supply a seed (random number) and how many bits to generate
function bits = getBits(seed, N)

    % Ensure valid seed
    if seed == 0
        error('Seed must be non-zero');
    end

    % state = uint32(seed);
    % bits  = false(1, N);
    % 
    % for k = 1:N
    %     bits(k) = bitand(state, 1);
    % 
    %     newbit = bitxor( ...
    %         bitxor(bitget(state,32), bitget(state,22)), ...
    %         bitxor(bitget(state,2),  bitget(state,1)) );
    % 
    %     state = bitshift(state, -1);
    %     state = bitset(state, 32, newbit);
    % end
    bits = randi([0 1], 1, N);
end