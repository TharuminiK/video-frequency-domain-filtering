clc;
clear;
close all;

%loading the video
videoFile = 'Original_video.mp4';
vidObj = VideoReader(videoFile);

fprintf('Video loaded successfully.\n');
fprintf('Video file: %s\n', videoFile);
fprintf('Frame rate: %.2f fps\n', vidObj.FrameRate);
fprintf('Duration: %.2f seconds\n', vidObj.Duration);
fprintf('Resolution: %d x %d\n', vidObj.Width, vidObj.Height);

%Create output folder
outputFolder = 'results';
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

% Extract 5 frames from 15% to 85% of video duration
times = linspace(vidObj.Duration * 0.15, vidObj.Duration * 0.85, 5);
frames = cell(1,5);

for k = 1:5
    vidObj.CurrentTime = times(k);
    frames{k} = readFrame(vidObj);

    % Save extracted frame
    imwrite(frames{k}, fullfile(outputFolder, sprintf('frame%d.jpg', k)));
end

% Display extracted frames
figure('Name','Five Extracted Frames','NumberTitle','off');
for k = 1:5
    subplot(2,3,k);
    imshow(frames{k});
    title(sprintf('Frame %d at %.2f s', k, times(k)));
end

fprintf('Five frames extracted and saved.\n');
fprintf('Frames saved in folder: %s\n\n', outputFolder);

% Selected 3 frames based on visual inspection
selectedIndices = [2 3 5];
selectedFrameNames = {'Frame 2', 'Frame 3', 'Frame 5'};

% Store selected frames
selectedFrames = cell(1, length(selectedIndices));
for i = 1:length(selectedIndices)
    selectedFrames{i} = frames{selectedIndices(i)};
end

fprintf('Selected frames for analysis: Frame 2, Frame 3, Frame 5\n\n');

% grayscale, FFT, and magnitude
grayFrames = cell(1, length(selectedFrames));
F_shifted_all = cell(1, length(selectedFrames));
magnitudeSpectra = cell(1, length(selectedFrames));

figure('Name','FFT Analysis of Selected Frames','NumberTitle','off');

for i = 1:length(selectedFrames)

    img = selectedFrames{i};

    % Convert to grayscale if RGB
    if size(img, 3) == 3
        grayImg = rgb2gray(img);
    else
        grayImg = img;
    end

    % Convert to double
    grayImg = im2double(grayImg);

    % Compute 2D FFT and shift
    F = fft2(grayImg);
    F_shifted = fftshift(F);

    % Magnitude spectrum (log scale)
    magnitudeSpectrum = log(1 + abs(F_shifted));

    % Store results
    grayFrames{i} = grayImg;
    F_shifted_all{i} = F_shifted;
    magnitudeSpectra{i} = magnitudeSpectrum;

    % Save grayscale and spectrum images
    imwrite(grayImg, fullfile(outputFolder, sprintf('gray_selected_frame_%d.jpg', selectedIndices(i))));
    imwrite(mat2gray(magnitudeSpectrum), fullfile(outputFolder, sprintf('spectrum_selected_frame_%d.jpg', selectedIndices(i))));

    % Display grayscale image
    subplot(3,2,2*i-1);
    imshow(grayImg, []);
    title(sprintf('Grayscale - %s', selectedFrameNames{i}));

    % Display magnitude spectrum
    subplot(3,2,2*i);
    imshow(magnitudeSpectrum, []);
    title(sprintf('Magnitude Spectrum - %s', selectedFrameNames{i}));
end

fprintf('FFT analysis completed for selected frames.\n');
fprintf('Grayscale images and magnitude spectra saved.\n\n');

%ideal LPF and Gaussian LPF
D0_main = 70;   % Main cutoff frequency

for i = 1:length(selectedFrames)

    grayImg = grayFrames{i};
    F_shifted = F_shifted_all{i};

    [M, N] = size(grayImg);
    [u, v] = meshgrid(1:N, 1:M);

    % Center coordinates
    u0 = floor(N/2) + 1;
    v0 = floor(M/2) + 1;

    % Distance from center
    D = sqrt((u - u0).^2 + (v - v0).^2);

    % Ideal Low-Pass Filter
    H_ideal = double(D <= D0_main);

    % Gaussian Low-Pass Filter
    H_gaussian = exp(-(D.^2) / (2 * D0_main^2));

    % Apply filters
    G_ideal = F_shifted .* H_ideal;
    G_gaussian = F_shifted .* H_gaussian;

    % Inverse FFT
    ideal_filtered = real(ifft2(ifftshift(G_ideal)));
    gaussian_filtered = real(ifft2(ifftshift(G_gaussian)));

    % Save outputs
    imwrite(mat2gray(ideal_filtered), fullfile(outputFolder, sprintf('ideal_filtered_frame_%d_D0_%d.jpg', selectedIndices(i), D0_main)));
    imwrite(mat2gray(gaussian_filtered), fullfile(outputFolder, sprintf('gaussian_filtered_frame_%d_D0_%d.jpg', selectedIndices(i), D0_main)));

    % Display filtering results
    figure('Name', sprintf('Filtering Results - %s', selectedFrameNames{i}), 'NumberTitle', 'off');

    subplot(2,3,1);
    imshow(grayImg, []);
    title('Original Grayscale');

    subplot(2,3,2);
    imshow(log(1 + abs(F_shifted)), []);
    title('Magnitude Spectrum');

    subplot(2,3,3);
    imshow(H_ideal, []);
    title('Ideal LPF Mask');

    subplot(2,3,4);
    imshow(ideal_filtered, []);
    title(sprintf('Ideal LPF Output (D0 = %d)', D0_main));

    subplot(2,3,5);
    imshow(H_gaussian, []);
    title('Gaussian LPF Mask');

    subplot(2,3,6);
    imshow(gaussian_filtered, []);
    title(sprintf('Gaussian LPF Output (D0 = %d)', D0_main));
end

fprintf('Ideal LPF and Gaussian LPF filtering completed.\n');
fprintf('Filtered images saved.\n\n');

% Gaussian LPF comparing for differant cuttoff frequencies
D0_values = [50, 70, 90];

for i = 1:length(selectedFrames)

    grayImg = grayFrames{i};
    F_shifted = F_shifted_all{i};

    [M, N] = size(grayImg);
    [u, v] = meshgrid(1:N, 1:M);

    % Center coordinates
    u0 = floor(N/2) + 1;
    v0 = floor(M/2) + 1;

    % Distance from center
    D = sqrt((u - u0).^2 + (v - v0).^2);

    figure('Name', sprintf('Gaussian LPF Comparison - %s', selectedFrameNames{i}), 'NumberTitle', 'off');

    % Show original image
    subplot(2,3,1);
    imshow(grayImg, []);
    title('Original Grayscale');

    % Show spectrum
    subplot(2,3,2);
    imshow(log(1 + abs(F_shifted)), []);
    title('Magnitude Spectrum');

    % Apply Gaussian LPF for each D0
    for j = 1:length(D0_values)
        D0 = D0_values(j);

        H_gaussian = exp(-(D.^2) / (2 * D0^2));
        G_gaussian = F_shifted .* H_gaussian;
        gaussian_filtered = real(ifft2(ifftshift(G_gaussian)));

        % Display
        subplot(2,3,j+3);
        imshow(gaussian_filtered, []);
        title(sprintf('Gaussian LPF Output (D0 = %d)', D0));

        % Save
        imwrite(mat2gray(gaussian_filtered), fullfile(outputFolder, sprintf('gaussian_frame_%d_D0_%d.jpg', selectedIndices(i), D0)));
    end
end

fprintf('Gaussian LPF comparison completed for D0 = 50, 70, 90.\n');
fprintf('Comparison outputs saved.\n\n');

fprintf('FINAL SUMMARY OF ANALYSIS\n');
fprintf('Final video used           : %s\n', videoFile);
fprintf('Extracted frames           : 5 frames\n');
fprintf('Selected frames analyzed   : Frame 2, Frame 3, Frame 5\n');
fprintf('FFT analysis               : Completed for all selected frames\n');
fprintf('Filters applied            : Ideal LPF and Gaussian LPF\n');
fprintf('Gaussian cutoff values     : 50, 70, 90\n');
fprintf('Recommended filter         : Gaussian Low-Pass Filter\n');
fprintf('Recommended cutoff (D0)    : 70\n');
fprintf('All outputs saved in       : %s\n', outputFolder);
