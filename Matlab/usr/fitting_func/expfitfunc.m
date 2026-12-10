function f_est = expfitfun(lambda,t,f_t,t_fit,fft_FIR)
%   Fast exponential decay fitting using the decay constants only,
%   exponents coefficient is calculated and is not used as fititng variable
%   to increase efficiency.  input variable dimensionality should be
%   checked before input into this function

%   lamda=1/tau is 1xm vector of the inverse of the decay time constants
%   t_fit is a nx1 logic vector for fitting interval of t
%   t is the nx1 double of time vector
%   f_t is the f(t) nx1 double of function value vector
%   fft_FIR is the nx1 double of the fourier transform of the finite instrumental response


res=[];
try
    % number of sample point in t
    n_sample=numel(t);
    
    % calculate the decay
    X=exp(-t*lambda);
    % convolve FIR into exponential decays
    X=ifft(fft_FIR.*fft(X,n_sample,1),n_sample,1);

    % calculate coefficient for each exponents
    coeff = X\f_t;
    % constraint to only positive coefficient
    %coeff=coeff.*(coeff>=0);
    % calculated the estimated function
    f_est = X*coeff;

    %res=sum((f_est(t_fit)-f_t(t_fit)).^2);
catch exception
    message=exception.message;
    errordlg(sprintf('%s\n',message));
end