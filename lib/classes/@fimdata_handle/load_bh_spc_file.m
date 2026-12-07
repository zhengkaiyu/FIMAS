function [ status, message ] = load_bh_spc_file( obj, filename, autoload )
%LOAD_BH_SPC_FILE Import Becker and Hickl .spc FIFO data file
%  Supports all four hardware FIFO formats:
%    STD32   - SPC-13x/14x/15x/83x/93x and all modern SPC modules (default)
%    SPC6_32 - SPC-600/630 with 8-bit ADC (32-bit records)
%    SPC6_48 - SPC-600/630 with 12-bit ADC (48-bit / 6-byte records)
%    DPC230  - DPC-230 with 54-bit absolute timestamps
%
%  Multi-overflow records are now correctly decoded: when both INVALID and
%  MTOV bits are set simultaneously the lower 28 bits carry the overflow
%  count (which can be >> 1), giving accurate long-acquisition macro times.
%
%  Format is auto-detected from the accompanying .set file module ID.
%  SP_FIFO_TYP in the setup section overrides the module-derived format.

% -------------------------------------------------------------
% File Reader Constants, see ./lib/SPC_data_file_structure.h
% -------------------------------------------------------------
% use spc storage system in the format
% pixind|delaytime|gtime
% pixel index in the order of x|y|z|T(frameno) in a m x n x k x j matrix
% use sub2ind and ind2sub to convert for plot images

status=false;
% --- file header validity ---
FILE_HEADER_VALID='5555';
FILE_HEADER_INVALID='1111';

% --- .spc file specific masks ---
% masks for different parts of the frame
INVALID32=uint32(hex2dec('80000000'));      % Invalid
MTOV32=uint32(hex2dec('40000000'));         % Macro time overflow
INVALID_MTOV32=uint32(hex2dec('C0000000')); % Invalid + Macro time overflow
OVRUN32=uint32(hex2dec('20000000'));        % Fifo overrun, recording gap
ROUT32=uint32(hex2dec('F000'));             % Routing signals( inverted )
MT32=uint32(hex2dec('FFF'));                % Macro time
ADC32=uint32(hex2dec('0FFF0000'));          % ADC value
OV_CNT=uint32(hex2dec('0FFFFFFF'));         % Overflow count

% masks for the 1st frame in .spc file
RB_NO32=uint32(hex2dec('78000000'));        % routing bits number used during measurement
MT_CLK32=uint32(hex2dec('00FFFFFF'));       % macro time clock in 0.1 ns units
M_FILE32=uint32(hex2dec('02000000'));       %// file with markers
R_FILE32=uint32(hex2dec('04000000'));       %// file with raw data ( diagnostic mode only )

MARKER_FRAME=uint32(hex2dec('90000000'));
% external markers
MARKER0=uint32(hex2dec('90001000'));
MARKER1=uint32(hex2dec('90002000'));
MARKER2=uint32(hex2dec('90004000'));
MARKER3=uint32(hex2dec('90008000'));

% external marker assignment
P_MARK32=MARKER0;   %pixel marker
L_MARK32=MARKER1;   %line  marker
F_MARK32=MARKER2;   %frame marker
HW_MARK32=MARKER3;  %hardware marker

% --------------
BH_File_Header=struct('revision',{''},...% software revision number  (lower 4 bits >= 10(decimal))
    'info_offs',{''},...% offset of the info part which contains general text information (Title, date, time, contents etc.)
    'info_length',{''},...% length of the info part
    'setup_offs',{''},... % offset of the setup text data (system parameters, display parameters, trace parameters etc.)
    'setup_length',{''},...% length of the setup data
    'data_block_offs',{''},...% offset of the first data block
    'no_of_data_blocks',{''},...% no_of_data_blocks valid only when in 0 .. 0x7ffe range,if equal to 0x7fff  the  field 'reserved1' contains valid no_of_data_blocks
    'data_block_length',{''},...% length of the longest block in the file
    'meas_desc_block_offs',{''},...% offset to 1st. measurement description block (system parameters connected to data blocks)
    'no_of_meas_desc_blocks',{''},...% number of measurement description blocks
    'meas_desc_block_length',{''},...% length of the measurement description blocks
    'header_valid',{''},... % valid: 0x5555, not valid: 0x1111
    'reserved1',{''},...% reserved1 now contains no_of_data_blocks
    'reserved2',{''},...
    'chksum',{''});% checksum of file header
BH_File_Header_format={'short','long','short','long','short','long','short',...
    'long','long','short','short','ushort','ulong','ushort','ushort'};%header_format_for_sdt_file
%------file info------
File_Info=struct('ID',{''},...
    'Title',{''},...
    'Version',{''},...
    'Revision',{''},...
    'Date',{''},...
    'Time',{''},...
    'Author',{''},...
    'Company',{''},...
    'Contents',{''});
File_Info_format='char';
%------setup info------
Setup_Info='';
Setup_ASCII_format='schar';
%binary part of setup is ignore as we are not interested in recreating the
%display on SPCM software
BIN_DATA_FORMAT='uint32';

info=struct('file_header',{BH_File_Header},...
    'file_info',{File_Info},...
    'setup_info',{Setup_Info});

try
    %%
    %===================
    %=====Load Data=====
    %===================
    %open file
    [data_fid,message]=fopen(filename,'r');
    if data_fid>=3 %successfully opened
        %=================================
        %=======FILE INFORAMATION=========
        %=================================
        
        %find corresponding .set file
        set_filename=cat(2,filename(1:end-4),'.set');
        set_fid=fopen(set_filename,'r');
        %if found
        %===================================
        %=======read config files .set========
        %===================================
        if (set_fid>=3)
            nosetfile=false;
            status=true;
            %============================
            %==Read File Header Section==
            %============================
            % get field names from the header format
            f_name=fieldnames(BH_File_Header);
            % fill in file header info
            for n=1:length(BH_File_Header_format)
                info.file_header.(f_name{n})=fread(set_fid,1,BH_File_Header_format{n});
            end
            %check module identification
            % Full BH module ID table (bits[11:4] of revision field)
            BH_MODULE_ID_TABLE={...
                32,'SPC-130',  'STD32';...  % 0x20
                33,'SPC-600',  'SPC6_32';...% 0x21 (8-bit ADC, 32-bit record)
                34,'SPC-630',  'SPC6_32';...% 0x22 (8-bit ADC, 32-bit record, 48-bit also possible)
                35,'SPC-700',  'STD32';...  % 0x23
                36,'SPC-730',  'STD32';...  % 0x24
                37,'SPC-830',  'STD32';...  % 0x25
                38,'SPC-140',  'STD32';...  % 0x26
                39,'SPC-930',  'STD32';...  % 0x27
                40,'SPC-150',  'STD32';...  % 0x28
                41,'DPC-230',  'DPC230';... % 0x29
                42,'SPC-130EM','STD32';...  % 0x2a
                43,'SPC-160',  'STD32';...  % 0x2b
                46,'SPC-150N', 'STD32';...  % 0x2e
                128,'SPC-150NX','STD32';... % 0x80
                129,'SPC-160X','STD32';...  % 0x81
                130,'SPC-160PCIE','STD32';...% 0x82
                131,'SPC-130EMN','STD32';...% 0x83
                132,'SPC-180N','STD32';...  % 0x84
                133,'SPC-180NX','STD32';... % 0x85
                134,'SPC-180NXX','STD32';...% 0x86
                135,'SPC-180N-USB','STD32';...% 0x87
                136,'SPC-130IN','STD32';... % 0x88
                137,'SPC-130INX','STD32';...% 0x89
                138,'SPC-130INXX','STD32';...% 0x8a
                139,'SPC-QC-104','STD32';...% 0x8b
                140,'SPC-QC-004','STD32'};  % 0x8c
            mod_id = bitshift(bitand(info.file_header.revision, hex2dec('FF0')), -4);
            mod_row = find(cell2mat(BH_MODULE_ID_TABLE(:,1)) == mod_id);
            if isempty(mod_row)
                info.hwmodule = sprintf('UNKNOWN(0x%02X)', mod_id);
                spc_format = 'STD32'; % safe default
                fprintf('Unknown hardware module ID 0x%02X, defaulting to STD32 format\n', mod_id);
            else
                info.hwmodule = BH_MODULE_ID_TABLE{mod_row, 2};
                spc_format    = BH_MODULE_ID_TABLE{mod_row, 3};
            end
            fprintf('Module: %s  |  FIFO format: %s\n', info.hwmodule, spc_format);
            % SPC-600/630 can also use 48-bit records depending on firmware/setting
            % Check SP_FIFO_TYP from setup: 0=STD32, 1=SPC6_32, 2=SPC6_48
            if isfield(info,'setup_info') && isfield(info.setup_info,'SP_FIFO_TYP')
                switch info.setup_info.SP_FIFO_TYP
                    case 0,  spc_format = 'STD32';
                    case 1,  spc_format = 'SPC6_32';
                    case 2,  spc_format = 'SPC6_48';
                end
                fprintf('SP_FIFO_TYP override -> format: %s\n', spc_format);
            end
            %check file header is valid
            switch dec2hex(info.file_header.header_valid)
                case FILE_HEADER_VALID
                    fprintf('%s\n','valid file header');
                case FILE_HEADER_INVALID
                    error_msg='!INVALID FILE HEADER!';
                    fprintf('%s\n',error_msg);
                    return;
            end
            %============================
            %===Read File Information====
            %============================
            
            if ftell(set_fid)==info.file_header.info_offs %check file position is correct
                buffer=fread(set_fid,info.file_header.info_length,File_Info_format);
                if strmatch(char(buffer(1:15)'),'*IDENTIFICATION')
                    buffer=char(buffer(16:end)');%skip *IDENTIFICATION
                    f_name=fieldnames(info.file_info);f_name{end+1}='*END';
                    for n=1:length(f_name)-1
                        pos(1)=strfind(buffer,f_name{n});
                        pos(2)=strfind(buffer,f_name{n+1});
                        temp=char(buffer(pos(1):pos(2)-1));
                        temp=regexp(temp,'(:[ \S]*)','match');
                        info.file_info.(f_name{n})=temp{1}(2:end);
                    end
                else
                    error_msg='!''*IDENTIFICATION'' NOT FOUND IN FILE INFO!';
                    fprintf('%s\n',error_msg);
                    return;
                end
            else
                fprintf('%s\n','File Information Offset error');
            end
            %============================
            %========Read Setup==========
            %============================
            %ASCII part
            %CFD:LL=Limit Low, LH=Limit Hight,ZC=Zero crossing,HF=Hold time
            %SYN:ZC=Zero crossing,FD=Frequency Divider,FQ=Threshold,HF=Holdoff
            %TAC:R=Range,G=gain,OF=offset,LL=Limit Low,LH=Limit
            %     High,TC=Time/Channel, TD=Time/Division
            %ADC:RE=Resolution
            if ftell(set_fid)==info.file_header.setup_offs
                buffer=fread(set_fid,info.file_header.setup_length,Setup_ASCII_format);
                buffer=char(buffer');
                buffer=regexp(buffer,'*END','split');
                binbuffer=buffer{2};%binary part
                buffer=buffer{1};% only ascii part
                buffer=regexp(buffer,'\n','split');% split string into each row
                sys_para_bound=find(cellfun(@(x)~isempty(x),regexp(buffer,'SYS_PARA_BEGIN|SYS_PARA_END','match')));% find system parameter boundary
                % read individual system parameters
                for idx=sys_para_bound(1)+1:sys_para_bound(2)-1
                    [temp,i]=regexp(buffer{idx},'\W*','split');
                    fname=temp{3};
                    switch temp{4}
                        case 'C'
                            val=temp{5};
                        case 'S'
                            val=buffer{idx}(i(4)+1:i(end)-1);
                        case {'I','F','L','U'}
                            val=str2double(buffer{idx}(i(4)+1:i(end)-1));
                        case {'B'}
                            val=logical(str2double(temp{5}));
                    end
                    info.setup_info.(fname)=val;
                end
            else
                fprintf('%s\n','Setup Information size error!');
            end
            %Binary part
            
            clear binbuffer;
            fclose(set_fid);
            
            present_channel = info.setup_info.SP_IMG_RX;
            dtime_step = info.setup_info.SP_TAC_TC;                         %delaytime step
            dtime_max = info.setup_info.SP_TAC_R/info.setup_info.SP_TAC_G;  %only carry 1 sig fig
            dtime_start = dtime_step;dtime_stop=dtime_max;
            n_dtime_step = info.setup_info.SP_ADC_RE;
            % get image size from info data
            pixel_per_line=info.setup_info.SP_IMG_X;
            line_per_frame=info.setup_info.SP_IMG_Y;
        else
            nosetfile=true;
            fprintf('unable to find/open .set file\n');
            [~,info.file_info.Title,~]=fileparts(filename);
            info.setup_info.SP_COL_T=[];
            present_channel = 1;
            % default TAC setting for SPC150/SPC830
            dtime_step = 4.8861e-11;                         %delaytime step
            dtime_max = 5.0034e-08/4;  %only carry 1 sig fig
            dtime_start = dtime_step;dtime_stop=dtime_max;
            n_dtime_step = 256;
            % get image size from info data
            pixel_per_line=256;
            line_per_frame=256;
            % default to STD32 when no .set file found
            spc_format = 'STD32';
        end
        clear buffer temp;
        %===================================
        %=======read data files .spc========
        %===================================
        fseek(data_fid,0,'eof');
        eof_marker=ftell(data_fid);
        fseek(data_fid,0,'bof');

        % ---------------------------------------------------------------
        % Dispatch to format-specific FIFO parser
        % ---------------------------------------------------------------
        switch spc_format
            % -----------------------------------------------------------
            case 'STD32'
            % SPC-13x/14x/15x/83x/93x and most modern modules
            % Record layout (32-bit):
            %   bit31 = INVALID, bit30 = MTOV, bit29 = GAP
            %   bits[27:16] = ADC[11:0], bits[15:12] = ROUT[3:0]
            %   bits[11:0]  = MT[11:0]
            %   Special: INVALID=1, MTOV=1, INVALID=0 -> multi-overflow,
            %            count in bits[27:0]
            % -----------------------------------------------------------
            info.NumberOfRecords = eof_marker / 4;
            data = fread(data_fid, info.NumberOfRecords, 'uint32=>uint32');
            fclose(data_fid);

            % --- decode first record (file header word) ---
            routing_bit_num = double(bitand(data(1), RB_NO32)) / 2^27;
            macroclk_unit   = double(bitand(data(1), MT_CLK32)) * 0.1e-9; % seconds
            marker_file     = double(bitand(data(1), M_FILE32)) / 2^25;
            data(1) = INVALID_MTOV32; % neutralise header word

            OV_TIME32 = macroclk_unit * 2^12; % 12-bit MT overflow period

            % --- classify every record ---
            is_invalid = logical(bitand(data, INVALID32)); % bit31
            is_mtov    = logical(bitand(data, MTOV32));    % bit30
            is_gap     = logical(bitand(data, OVRUN32));   % bit29

            % Multi-overflow: INVALID=1 AND MTOV=1 simultaneously
            % The lower 28 bits carry the overflow count (can be > 1).
            % Single overflow: INVALID=0 AND MTOV=1 -> add exactly 1.
            is_multi_ov  = is_invalid & is_mtov;   % combined flag record
            is_single_ov = (~is_invalid) & is_mtov; % normal single-OV record

            % Build cumulative overflow counter (scalar walk, vectorised)
            ov_increment            = zeros(numel(data), 1, 'double');
            ov_increment(is_single_ov) = 1;
            multi_ov_idx            = find(is_multi_ov);
            ov_increment(multi_ov_idx) = double(bitand(data(multi_ov_idx), OV_CNT));
            cumulative_ov           = cumsum(ov_increment);

            % --- global (macro) time ---
            gtime = cumulative_ov * OV_TIME32 + ...
                    double(bitand(data, MT32)) * macroclk_unit;

            % --- delay (micro) time ---
            dtime_bin = ceil(n_dtime_step / 256);
            t = dtime_start : dtime_step : dtime_stop;
            dtime = (4095 - double(bitand(data, ADC32)) / 2^16) * dtime_max / 4096;

            % --- photon validity (INVALID=0, not an overflow/marker record) ---
            invalid_data = is_invalid | is_mtov; % overflow records are not photons

            % --- markers ---
            if marker_file == 1
                % Marker records: INVALID=1, bit28=1 (0x90000000 base)
                % Marker type encoded in ROUT bits [15:12]
                is_marker    = is_invalid & logical(bitand(data, uint32(hex2dec('10000000'))));
                marker_pixel = is_marker & logical(bitand(data, uint32(hex2dec('1000')))); % ROUT bit12
                marker_line  = is_marker & logical(bitand(data, uint32(hex2dec('2000')))); % ROUT bit13
                marker_frame = is_marker & logical(bitand(data, uint32(hex2dec('4000')))); % ROUT bit14
                marker_hw    = is_marker & logical(bitand(data, uint32(hex2dec('8000')))); % ROUT bit15
                invalid_data = invalid_data | is_marker; % markers are not photons either
            end
            clear data ov_increment cumulative_ov is_invalid is_mtov is_gap is_single_ov is_multi_ov;

            % -----------------------------------------------------------
            case 'SPC6_32'
            % SPC-600/630 32-bit record (8-bit ADC):
            %   bit31 = INVALID, bit30 = MTOV, bit29 = GAP
            %   bits[26:24] = ROUT[2:0], bits[24:8] = MT[16:0], bits[7:0] = ADC[7:0]
            %   Multi-overflow: INVALID=1, MTOV=1, count in bits[27:0]
            % -----------------------------------------------------------
            ADC_SPC6  = uint32(hex2dec('FF'));        % bits[7:0]
            MT_SPC6   = uint32(hex2dec('1FFFF00'));   % bits[24:8]  -> shift right 8
            ROUT_SPC6 = uint32(hex2dec('7000000'));   % bits[26:24] -> shift right 24
            OV_PERIOD_SPC6 = 2^17; % 17-bit macro time

            info.NumberOfRecords = eof_marker / 4;
            data = fread(data_fid, info.NumberOfRecords, 'uint32=>uint32');
            fclose(data_fid);

            % First record = file header
            routing_bit_num = double(bitand(data(1), RB_NO32)) / 2^27;
            macroclk_unit   = double(bitand(data(1), MT_CLK32)) * 0.1e-9;
            marker_file     = double(bitand(data(1), M_FILE32)) / 2^25;
            data(1) = INVALID_MTOV32;

            macroclk_unit_eff = macroclk_unit; % same clock, wider MT field
            OV_TIME_SPC6 = macroclk_unit_eff * OV_PERIOD_SPC6;

            is_invalid  = logical(bitand(data, INVALID32));
            is_mtov     = logical(bitand(data, MTOV32));
            is_multi_ov = is_invalid & is_mtov;
            is_single_ov= (~is_invalid) & is_mtov;

            ov_increment = zeros(numel(data), 1, 'double');
            ov_increment(is_single_ov) = 1;
            multi_ov_idx = find(is_multi_ov);
            ov_increment(multi_ov_idx) = double(bitand(data(multi_ov_idx), OV_CNT));
            cumulative_ov = cumsum(ov_increment);

            mt_vals = double(bitand(data, MT_SPC6)) / 2^8; % shift right 8
            gtime   = cumulative_ov * OV_TIME_SPC6 + mt_vals * macroclk_unit_eff;

            dtime_bin   = 1; % 8-bit ADC, no binning needed
            n_dtime_step= 256;
            dtime_max   = info.setup_info.SP_TAC_R / info.setup_info.SP_TAC_G;
            dtime_step  = dtime_max / 256;
            dtime_start = dtime_step; dtime_stop = dtime_max;
            t           = dtime_start : dtime_step : dtime_stop;
            dtime       = (255 - double(bitand(data, ADC_SPC6))) * dtime_max / 256;

            invalid_data = is_invalid | is_mtov;
            if marker_file == 1
                is_marker    = is_invalid & logical(bitand(data, uint32(hex2dec('10000000'))));
                marker_pixel = is_marker & logical(bitand(data, uint32(hex2dec('1000'))));
                marker_line  = is_marker & logical(bitand(data, uint32(hex2dec('2000'))));
                marker_frame = is_marker & logical(bitand(data, uint32(hex2dec('4000'))));
                marker_hw    = is_marker & logical(bitand(data, uint32(hex2dec('8000'))));
                invalid_data = invalid_data | is_marker;
            end
            clear data ov_increment cumulative_ov is_invalid is_mtov is_single_ov is_multi_ov mt_vals;

            % -----------------------------------------------------------
            case 'SPC6_48'
            % SPC-600/630 48-bit record (12-bit ADC):
            %   6 bytes per record:
            %   Byte0 [7:4]=ADC[11:8]  Byte0[3:0]=ADC[7:4]
            %   Byte1 [7:4]=ADC[3:0]   Byte1[3:0]=ROUT[7:4]
            %   Byte2 = MT[7:0]
            %   Byte3 [7]=INVALID [6]=MTOV [5]=GAP  Byte3[3:0]=ROUT[3:0]
            %   Byte4 = MT[15:8]
            %   Byte5 = MT[23:16]
            % -----------------------------------------------------------
            n_bytes = eof_marker;
            if mod(n_bytes, 6) ~= 0
                warning('SPC6_48: file size not a multiple of 6, truncating');
                n_bytes = n_bytes - mod(n_bytes, 6);
            end
            info.NumberOfRecords = n_bytes / 6;
            raw_bytes = fread(data_fid, n_bytes, 'uint8=>uint8');
            fclose(data_fid);

            % Reshape to N x 6 matrix
            raw_bytes = reshape(raw_bytes, 6, info.NumberOfRecords)'; % Nx6

            adc_vals  = uint16(raw_bytes(:,1)) * 16 + uint16(bitshift(raw_bytes(:,2), -4));
            rout_vals = uint8(bitand(raw_bytes(:,2), uint8(15))) * 16 + uint8(bitand(raw_bytes(:,4), uint8(15)));
            mt_vals   = uint32(raw_bytes(:,3)) + uint32(raw_bytes(:,5))*256 + uint32(raw_bytes(:,6))*65536;
            ctrl_byte = raw_bytes(:,4);
            is_invalid= logical(bitand(ctrl_byte, uint8(128)));
            is_mtov   = logical(bitand(ctrl_byte, uint8(64)));
            is_gap    = logical(bitand(ctrl_byte, uint8(32)));

            % First record: interpret as header-compatible info
            % (SPC6_48 files may not have the same 1st-record header; use setup values)
            routing_bit_num = present_channel;
            macroclk_unit   = dtime_step; % best estimate from setup
            if isfield(info.setup_info,'SP_MACRO_TIME_CLK')
                macroclk_unit = info.setup_info.SP_MACRO_TIME_CLK * 1e-9;
            end
            marker_file = 0; % markers are not standard in SPC6_48 mode

            OV_PERIOD_SPC648 = 2^24;
            OV_TIME_SPC648   = macroclk_unit * OV_PERIOD_SPC648;

            % Nullify first record
            is_invalid(1) = true; is_mtov(1) = true;

            is_multi_ov  = is_invalid & is_mtov;
            is_single_ov = (~is_invalid) & is_mtov;

            ov_increment = zeros(info.NumberOfRecords, 1, 'double');
            ov_increment(is_single_ov) = 1;
            % No multi-overflow count field in SPC6_48 header; treat as 1
            ov_increment(is_multi_ov)  = 1;
            cumulative_ov = cumsum(ov_increment);

            gtime = cumulative_ov * OV_TIME_SPC648 + double(mt_vals) * macroclk_unit;

            dtime_max_48 = info.setup_info.SP_TAC_R / info.setup_info.SP_TAC_G;
            dtime_bin    = 1;
            n_dtime_step = 4096; % 12-bit ADC
            dtime_step   = dtime_max_48 / 4096;
            dtime_start  = dtime_step; dtime_stop = dtime_max_48;
            t    = dtime_start : dtime_step : dtime_stop;
            dtime= (4095 - double(adc_vals)) * dtime_max_48 / 4096;

            invalid_data = is_invalid | is_mtov;
            clear raw_bytes adc_vals rout_vals mt_vals ctrl_byte ov_increment cumulative_ov ...
                  is_invalid is_mtov is_gap is_single_ov is_multi_ov;

            % -----------------------------------------------------------
            case 'DPC230'
            % DPC-230: 32-bit records with 3 types (bits[31:30]):
            %   00 = Photon event  : bits[29:24]=channel, bits[23:0]=TS_low (lower 24 bits of 54-bit timestamp)
            %   01 = Time overflow : bits[29:0] = TS_high (upper 30 bits, left-shifted 24)
            %   11 = Descriptor    : bits[27:0] = TPB (time per bin, in femtoseconds)
            % -----------------------------------------------------------
            info.NumberOfRecords = eof_marker / 4;
            data = fread(data_fid, info.NumberOfRecords, 'uint32=>uint32');
            fclose(data_fid);

            marker_file     = 0;
            routing_bit_num = present_channel;

            % Extract record type
            rec_type = bitshift(data, -30); % 0,1,2,3

            % Time Per Bin (femtoseconds) from descriptor record
            desc_idx = find(rec_type == 3, 1, 'first');
            if ~isempty(desc_idx)
                tpb_fs  = double(bitand(data(desc_idx), uint32(hex2dec('0FFFFFFF'))));
            else
                tpb_fs = 50000; % default 50 ps = 50000 fs for DPC-230
            end
            tpb_s = tpb_fs * 1e-15; % seconds per bin

            % Reconstruct 54-bit absolute timestamps
            % TIME records (type=01) carry TS[53:24]; photon records carry TS[23:0]
            ts_high = uint64(0);
            n_rec   = numel(data);
            gtime   = zeros(n_rec, 1, 'double');
            dtime   = zeros(n_rec, 1, 'double');
            invalid_data = true(n_rec, 1);

            for k = 1:n_rec
                rt = rec_type(k);
                if rt == 1
                    % TIME record: upper 30 bits shifted left by 24
                    ts_high = uint64(bitand(data(k), uint32(hex2dec('3FFFFFFF')))) * uint64(2^24);
                elseif rt == 0
                    % Photon event
                    ts_low        = uint64(bitand(data(k), uint32(hex2dec('00FFFFFF'))));
                    abs_ts        = double(ts_high + ts_low);
                    gtime(k)      = abs_ts * tpb_s;
                    invalid_data(k) = false;
                    % DPC-230 has no separate micro-time; use channel as proxy
                    dtime(k)      = 0;
                end
                % type=3 (descriptor) and type=2 are not photons
            end
            clear data rec_type;

            % DPC-230: no meaningful micro-time axis; create a dummy 1-bin axis
            dtime_bin    = 1;
            n_dtime_step = 1;
            dtime_step   = 1;
            dtime_start  = 0; dtime_stop = 1;
            t            = [0, 1];
            macroclk_unit = tpb_s;
            OV_TIME32     = tpb_s * 2^24;

            otherwise
                error('load_bh_spc_file: unknown SPC format: %s', spc_format);
        end % switch spc_format

        % --- image parameters: parse markers into position arrays ---
        if exist('marker_file','var') && marker_file == 1
            pixel_pos   = find(marker_pixel);
            line_pos    = find(marker_line);
            frame_pos   = find(marker_frame);
            hwmarker_pos= find(marker_hw);
            clear marker_frame marker_line marker_pixel marker_hw;
        end
        if isempty(autoload)
            % ask if want auto load
            button=questdlg(sprintf('Loading %s by: ?',filename),'Loading procedure','manual','auto','auto');
            switch button
                case 'auto'
                    manualload=false;
                    forcemanualinput=false;
                case 'manual'
                    manualload=true;
                    forcemanualinput=true;
                otherwise
                    return;
            end
        else
            manualload=false;
            forcemanualinput=false;
        end
        
        dsformat='spc';
        if exist('marker_file','var') && marker_file==1 && exist('pixel_pos','var')
            %imaging frame signals (pixel_pos already set in format parser above)
            if isempty(pixel_pos)
                % cannot find any pixel clock data
                forcemanualinput=true;
                marker_file=false;% as if there was no marker
                error_msg='!no pixel clock data!';
                fprintf('%s\n',error_msg);
            else
                line_pos=line_pos;    % line stop mark - set by format parser above
                frame_pos=frame_pos;  % frame stop mark - set by format parser above
                % --- start getting data into clock data format ---
                framenum=numel(frame_pos);
                if framenum==0
                    % single frame linescan potentially has no frame marker
                    frame_pos=1;
                    framenum=numel(frame_pos);
                    [linenum,linestop_framenum]=histcounts(line_pos,frame_pos);
                    validline=(line_pos>=linestop_framenum(1)&line_pos<=linestop_framenum(end));
                    validpixel=(pixel_pos>=linestop_framenum(1)&pixel_pos<=linestop_framenum(end));
                    line_pos=line_pos(validline);
                    pixel_pos=pixel_pos(validpixel);
                    [pixelnum,~]=histcounts(pixel_pos,[1;line_pos]);
                else
                    % multi-frame time lapse
                    [linenum,linestop_framenum]=histcounts(line_pos,frame_pos);
                    validline=(line_pos>=linestop_framenum(1)&line_pos<=linestop_framenum(end));
                    validpixel=(pixel_pos>=linestop_framenum(1)&pixel_pos<=linestop_framenum(end));
                    line_pos=line_pos(validline);
                    pixel_pos=pixel_pos(validpixel);
                    [pixelnum,~]=histcounts(pixel_pos,line_pos);
                end
                validframe=[];failed_guess=0;
                % validate line per frame and pixel per line
                while isempty(validframe)
                    invalidframe=unique(find(linenum~=line_per_frame));
                    validframe=setxor(1:1:framenum,invalidframe);
                    if isempty(validframe)
                        possibleln=unique(linenum);
                        possibleln=possibleln(possibleln>0);
                        if manualload
                            % ask for input
                            answer=inputdlg(sprintf('Image line per frame seemed wrong.\nTry %s\n If unsure press cancel.',num2str(possibleln')),...
                                'Input required',1,{num2str(max(possibleln))});
                            if isempty(answer)
                                % cancel and went back to check
                                return;
                            else
                                temp=str2double(answer);
                                if temp==pixel_per_line
                                    % we got xy swapped over
                                    pixel_per_line=line_per_frame;
                                end
                                line_per_frame=temp;
                                failed_guess=failed_guess+1;
                                if failed_guess>2
                                    % assume user don't know the line number or that there was no line clock
                                    h=warndlg(sprintf('It seems there was no line clock or your guess was wrong.\nWe will try to proceed with your guess of %s lines per frame.',num2str(line_per_frame)),'Line Per Frame Error','modal');
                                    uiwait(h);
                                    break;
                                end
                            end
                        else
                            line_per_frame=num2str(max(possibleln));
                        end
                    end
                end
                possiblepn=unique(pixelnum);
                if manualload
                    answer=inputdlg(sprintf('Image pixel per line seemed wrong.\nTry %s',num2str(possiblepn')),...
                        'Input required',1,{num2str(max(possiblepn))});
                    if isempty(answer)
                        % cancel and went back to check
                        return;
                    else
                        temp=str2double(answer);
                        pixel_per_line=temp;
                        % ask if wish to autoload for the rest of the data
                        button = questdlg('Autoload for the rest of the import?','Auto Load?','No','Yes','Yes') ;
                        switch button
                            case 'Yes'
                                manualload=false;
                        end
                    end
                else
                    pixel_per_line=num2str(possiblepn');
                end
            end
        else
            % no marker need manual input
            forcemanualinput=true;
        end
        % when clock signals or markers are absent
        if forcemanualinput
            % no marker file we need to know width x height x nframe and
            % pixel dwell time
            validframe=1;
            invalidframe=0;
            pixeldwell=4;%us
            %ask for pixel/line/frame info
            % get binning information
            prompt = {'pixel number','line number','frame number','pixel dwell time(ms)'};
            dlg_title = cat(2,'Data size information',obj.data(obj.current_data).dataname);
            num_lines = 1;
            def = {'256','256','1','4'};
            answer = inputdlg(prompt,dlg_title,num_lines,def);
            if isempty(answer)
                % cancel and went back to check
                return;
            else
                temp=str2double(answer);
                pixel_per_line=temp(1);
                line_per_frame=temp(2);
                nFrame=temp(3);
                pixeldwell=temp(4)*1e-3;
            end
        end
        % ------------
        % display info
        if manualload
            % --- provide info to confirm loading ---
            temp = figure(...
                'WindowStyle','normal',...% able to use
                'MenuBar','none',...% no menu
                'Position',[100,100,1000,500],...% fixed size
                'Name',cat(2,'Raw DATA meta info: ',filename));% use data name
            % change metainfo window icon
            global SETTING;
            javaFrame = get(temp,'JavaFrame');
            javaFrame.setFigureIcon(javax.swing.ImageIcon(cat(2,SETTING.rootpath.icon_path,'main_icon.png')));
            % get new figure position
            pos=get(temp,'Position');
            % create table to display meta information
            obj.data(1).metainfo=info;
            [~,infomess]=obj.display_metainfo(1,1,[]);
            uitable(...
                'Parent',temp,...
                'Data',infomess,...% output metainfo
                'ColumnName',{'Field','Value'},...
                'Position',[0 0 pos(3)/2 pos(4)],...% maximise table
                'ColumnWidth',{floor(pos(3)/6) floor(1.5*pos(3)/6)-10},...
                'ColumnEditable',[false false]);% no editing required
            % create table to display data information
            infomess={'pixel/line',num2str(pixel_per_line);...
                'line/frame',num2str(line_per_frame);...
                '# of valid frame',num2str(numel(validframe));...
                '# of invalid frame',num2str(numel(invalidframe));...
                'dtime bin',num2str(dtime_bin)};
            uitable(...
                'Parent',temp,...
                'Data',infomess,...% output metainfo
                'ColumnName',{'Field','Value'},...
                'Position',[pos(3)/2 0 3*pos(3)/2 pos(4)],...% maximise table
                'ColumnWidth',{floor(pos(3)/8) floor(1.5*pos(3)/8)},...
                'ColumnEditable',[false false]);% no editing required
            button = questdlg('Check data info is correct','Proceed Further?','Cancel','Proceed','Proceed');
        else
            button='Proceed';
        end
        
        % ------------------------
        switch button
            case 'Proceed'
                if manualload
                    dsformat = questdlg('Use spc to minimise memory usage','Storage Format','ndim','spc','spc');
                end
                switch dsformat
                    case 'spc'
                        %assign data
                        data_end_pos=numel(obj.data);
                        obj.data(data_end_pos+1)=obj.data(1);
                        %increment
                        data_end_pos=data_end_pos+1;
                        obj.current_data=data_end_pos;
                        if marker_file==1
                            % get global Time
                            T=gtime(frame_pos);%convert to second
                            % correct frame clock
                            %clock_data format in Frame|Line|Pixel and to be converted using
                            %ind2sub function to pixind in data variable
                            clock_data=zeros(numel(gtime),3)*0.0;
                            % get frame clock
                            clock_data(frame_pos,1)=1;
                            clock_data(:,1)=cumsum(clock_data(:,1));
                            % get line clock
                            if isempty(line_pos)
                                % in case no line clock was registered
                                if numel(frame_pos)==1
                                    [pop,~,line_idx]=histcounts(gtime(1:end),line_per_frame);
                                    line_pos=cumsum(pop(:));
                                    %clock_data(:,2)=line_idx;
                                else
                                    [pop,~,line_idx]=arrayfun(@(fs,fe)histcounts(gtime(fs+1:fe),line_per_frame),[1;frame_pos(1:end)],[frame_pos(1:end);numel(gtime)],'UniformOutput',false);
                                    line_pos=cell2mat(cellfun(@(p)cumsum(p(:)),pop,'UniformOutput',false));
                                    %clock_data(2:end,2)=cell2mat(line_idx);
                                end
                            end
                            clock_data(line_pos,2)=1;
                            clock_data(frame_pos(2:end),2)=-linenum(1:end);
                            clock_overlap=intersect(frame_pos,line_pos);
                            clock_data(clock_overlap,2)=clock_data(clock_overlap,2)+1;
                            clock_data(:,2)=cumsum(clock_data(:,2))+1;
                            % get pixel clock
                            if isempty(pixel_pos)
                                % in case no pixel clock was registered
                                [~,~,pixel_idx]=arrayfun(@(ls,le)histcounts(gtime(ls+1:le),pixel_per_line+1),[1;line_pos(1:end)],[line_pos(1:end);numel(gtime)],'UniformOutput',false);
                                clock_data(2:end,3)=cell2mat(pixel_idx);
                            else
                                clock_data(pixel_pos,3)=1;
                                if framenum==1
                                    % single frame line scans
                                    clock_data(line_pos(1:end),3)=-pixelnum(1:end);
                                else
                                    % multi-frame time lapse
                                    clock_data(line_pos(2:end),3)=-pixelnum(1:end);
                                end
                                clock_overlap=intersect(line_pos,pixel_pos);
                                clock_data(clock_overlap,3)=clock_data(clock_overlap,3)+1;
                                clock_data(:,3)=cumsum(clock_data(:,3))+1;
                            end
                            clear pixel_pos line_pos frame_pos linestop_framenum pixelnum clock_overlap;
                            % get rid of clock data
                            validdata=(~invalid_data)&(clock_data(:,2)>0)&(clock_data(:,1)>0);
                            clear invalid_data;
                            clock_data=clock_data(validdata,:);
                            maxdim=max(clock_data);
                            pixel_per_line=maxdim(3);
                            line_per_frame=maxdim(2);
                            % convert to linear index for storage
                            %clock_data=sub2ind([pixel_per_line,line_per_frame,framenum], clock_data(:,3), clock_data(:,2), clock_data(:,1));
                            clock_data=sub2ind([pixel_per_line,line_per_frame,1,framenum], clock_data(:,3), clock_data(:,2), ones(size(clock_data,1),1),clock_data(:,1));
                            % assign dimension data
                            obj.data(data_end_pos).datainfo.bin_t=dtime_bin;
                            obj.data(data_end_pos).datainfo.X=0:1:(pixel_per_line-1)*1;
                            obj.data(data_end_pos).datainfo.Y=0:1:(line_per_frame-1)*1;
                            obj.data(data_end_pos).datainfo.Z=1:1:1;
                            obj.data(data_end_pos).datainfo.t=t;
                            obj.data(data_end_pos).datainfo.dt=t(2)-t(1);
                            obj.data(data_end_pos).datainfo.dX=double(1);
                            obj.data(data_end_pos).datainfo.dY=double(1);
                            obj.data(data_end_pos).datainfo.dZ=double(1);
                            obj.data(data_end_pos).datainfo.T=T;
                            if isempty(diff(T))
                                obj.data(data_end_pos).datainfo.dT=1;
                            else
                                obj.data(data_end_pos).datainfo.dT=mean(diff(T));
                            end
                        else
                            clock_data=zeros(numel(gtime),3)*0.0;
                            % get frame clock
                            frame_time=linspace(gtime(1),gtime(end)+gtime_step,nFrame+1);
                            [~,fidx]=histc(gtime,frame_time);
                            T=frame_time(2:end);
                            clock_data(:,1)=fidx;
                            % get line clock
                            nLine=line_per_frame*nFrame;
                            %linedwell=pixeldwell*pixel_per_line;
                            line_time=cell2mat(arrayfun(@(fs,fe)linspace(fs,fe-line_per_frame*pixeldwell,nLine+1),frame_time(1:end-1),frame_time(2:end),'UniformOutput',false));
                            linedwell=line_time(2)-line_time(1);
                            [~,lidx]=histc(gtime,line_time);
                            clock_data(:,2)=mod(lidx-1,line_per_frame)+1;
                            % get pixel clock
                            pixel_time=cell2mat(arrayfun(@(ls,le)ls:pixeldwell:le,line_time(1:end-1),line_time(2:end),'UniformOutput',false));
                            pixel_per_line=numel(pixel_time)/nLine;
                            [~,pidx]=histc(gtime,pixel_time);
                            clock_data(:,3)=mod(pidx-1,pixel_per_line)+1;
                            %[a,b,c]=index2sub(pidx,pixel_per_line*line_per_frame,pixel_per_line);
                            %clock_data(:,3)=a;clock_data(:,2)=b;clock_data(:,1)=c;
                            validdata=(~invalid_data)&(clock_data(:,1)>0);
                            clock_data=clock_data(validdata,:);
                            % add single z frame index
                            %check line
                            clock_data=sub2ind([pixel_per_line,line_per_frame,1,nFrame], clock_data(:,3), clock_data(:,2), ones(size(clock_data,1),1),clock_data(:,1));
                            % assign dimension data
                            obj.data(data_end_pos).datainfo.bin_t=dtime_bin;
                            obj.data(data_end_pos).datainfo.X=linspace(0,linedwell,pixel_per_line);
                            obj.data(data_end_pos).datainfo.Y=linspace(0,linedwell*line_per_frame,line_per_frame);
                            obj.data(data_end_pos).datainfo.Z=1:1:1;
                            obj.data(data_end_pos).datainfo.t=t;
                            obj.data(data_end_pos).datainfo.dt=t(2)-t(1);
                            obj.data(data_end_pos).datainfo.dX=pixeldwell;
                            obj.data(data_end_pos).datainfo.dY=linedwell;
                            obj.data(data_end_pos).datainfo.dZ=double(1);
                            obj.data(data_end_pos).datainfo.T=T;
                            obj.data(data_end_pos).datainfo.dT=mean(diff(T));
                        end
                        obj.data(data_end_pos).dataval=[clock_data,dtime(validdata),gtime(validdata)];
                        clear clock_data dtime gtime validdata;
                        %data information
                        f_name=fieldnames(info);
                        for f_idx=1:length(f_name)
                            obj.data(data_end_pos).metainfo.(f_name{f_idx})=info.(f_name{f_idx});
                        end
                        %obj.data(data_end_pos).datainfo.note='';
                        obj.data(data_end_pos).datainfo.T_acquisition=info.setup_info.SP_COL_T;
                        obj.data(data_end_pos).datainfo.last_change=datestr(now);
                        obj.data(data_end_pos).datainfo.data_idx=obj.current_data;
                        obj.data(data_end_pos).dataname=info.file_info.Title;
                        obj.data(data_end_pos).datainfo.data_dim=[numel(obj.data(data_end_pos).datainfo.t),...
                            numel(obj.data(data_end_pos).datainfo.X),...
                            numel(obj.data(data_end_pos).datainfo.Y),...
                            numel(obj.data(data_end_pos).datainfo.Z),...
                            numel(obj.data(data_end_pos).datainfo.T)];
                        obj.data(data_end_pos).datatype='DATA_SPC';
                        status=1;
                    case 'ndim'
                        % update valid frames
                        validframe=validframe(:)';
                        %line_per_frame=line_per_frame;
                        % update valid line index in valid frames
                        %linenum=linenum(validframe);
                        validlinenum=arrayfun(@(x)find(linestop_framenum==x),validframe,'UniformOutput',false);
                        %line_pos=line_pos(validlinenum{1}(1):validlinenum{end}(end));
                        temp=cellfun(@(x)line_pos(x),validlinenum,'UniformOutput',false);
                        signal_lineend=cellfun(@(x)x(2:end),temp,'UniformOutput',false);
                        signal_linestart=cellfun(@(x)x(1:end-1),temp,'UniformOutput',false);
                        % get pixel to each line
                        [pixelnum,~]=histc(pixel_pos,line_pos);
                        %[pixelnum,temp]=histc(pixel_linenum,cell2mat(validlinenum));
                        pixel_per_line=pixelnum(1);
                        %clear pixel_framenum pixelnum linestop_framenum linenum;
                        clear temp;
                        
                        frame_per_stack=numel(validframe);
                        % ------
                        %preallocate frame binning and stack
                        if frame_per_stack>1
                            frame_bin=frame_per_stack;
                            frame_skip=1;
                            answer=inputdlg({cat(2,'Number of frame to bin:(',num2str(frame_per_stack),') @ ',num2str(info.setup_info.DI_MAXCNT),' max count'),'Frame skip:'},'Frame Binning',1,{num2str(frame_bin),num2str(frame_skip)});
                            if ~isempty(answer)
                                frame_bin=str2double(answer{1});
                                frame_skip=str2double(answer{2});
                            end
                        else
                            frame_bin=1;
                            frame_skip=1;
                        end
                        
                        %frame to include in each slice
                        frame_sort=arrayfun(@(x)x:frame_skip:frame_per_stack,1:1:frame_skip,'UniformOutput',false);
                        frame_order=cellfun(@(x)num2cell(reshape(x(1:frame_bin*floor(numel(x)/frame_bin)),frame_bin,floor(numel(x)/frame_bin)),1),...
                            frame_sort,'UniformOutput',false);
                        % start loading frames
                        Zslice=1:1:numel(frame_sort);
                        Tpage=1:1:numel(frame_order{1});
                        %new data for each z
                        data_end_pos=numel(obj.data);
                        obj.data(data_end_pos+1)=obj.data(1);
                        data_end_pos=data_end_pos+1;
                        obj.current_data=data_end_pos;
                        obj.data(data_end_pos).dataval=zeros(n_dtime_step,pixel_per_line,line_per_frame,numel(Zslice),numel(Tpage));
                        T=zeros(1,numel(Tpage));
                        
                        %initialise waitbar
                        waitbar_handle = waitbar(0,'Please wait...','Progress Bar','Calculating...',...
                            'Name',cat(2,'Importing ',filename),...
                            'CreateCancelBtn',...
                            'setappdata(gcbf,''canceling'',1)',...
                            'WindowStyle','normal',...
                            'Color',[0.2,0.2,0.2]);
                        setappdata(waitbar_handle,'canceling',0);
                        javaFrame = get(waitbar_handle,'JavaFrame');
                        javaFrame.setFigureIcon(javax.swing.ImageIcon(cat(2,SETTING.rootpath.icon_path,'main_icon.png')));
                        % get total calculation step
                        pixel_per_frame=pixel_per_line*line_per_frame;
                        N_steps=numel(Tpage);barstep=0;
                        frame_count=1;
                        for Zsliceind=Zslice
                            %go through z slice
                            for Tpageind=Tpage
                                frame_data=zeros(n_dtime_step,pixel_per_frame);%temporary frame data storage
                                inpageframe=validframe(frame_order{Zsliceind}{Tpageind});
                                % bin in Time
                                parfor frameind=inpageframe
                                    %each time frame to bin together
                                    
                                    signal_ls=signal_linestart{frameind};
                                    signal_le=signal_lineend{frameind};
                                    
                                    %}
                                    %{
                            tempdata=arrayfun(@(ls,le)hist3([dtime(ls:le),gtime(ls:le)],'Nbins',...
                                [n_dtime_step,pixel_per_line]),...
                                signal_ls,signal_le,'UniformOutput',false);
                                    %}
                                    % check valid data
                                    %{
                            tempdata=arrayfun(@(ls,le)hist3([dtime(ls:le),gtime(ls:le)],'Edges',...
                                {t,linspace(gtime(ls),gtime(le),pixel_per_line)'}),...
                                signal_ls,signal_le,'UniformOutput',false);
                                    %}
                                    tempdata=arrayfun(@(ls,le)hist3([dtime(ls:le),gtime(ls:le)],'Edges',...
                                        {t,gtime(pixel_pos(pixel_pos>=ls&pixel_pos<=le))}),...
                                        signal_ls,signal_le,'UniformOutput',false);
                                    
                                    %save frame data
                                    frame_data=frame_data+cell2mat(tempdata');
                                    
                                end
                                % waitbar
                                frame_count=frame_count+1;
                                done=frame_count/N_steps;
                                % Report current estimate in the waitbar's message field
                                if floor(100*done)>=barstep
                                    % update waitbar
                                    waitbar(done,waitbar_handle,sprintf('%g%%',floor(100*done)));
                                    barstep=barstep+1;
                                end
                                % check waitbar
                                if getappdata(waitbar_handle,'canceling')
                                    message=sprintf('Data Import cancelled\n');
                                    delete(waitbar_handle);       % DELETE the waitbar; don't try to CLOSE it.
                                    return;
                                end
                                %assign data
                                obj.data(data_end_pos).dataval(:,:,:,Zsliceind,Tpageind)=reshape(frame_data,[n_dtime_step,pixel_per_line,line_per_frame,1,1]);
                                %frame_data=zeros(n_dtime_step,pixel_per_frame);
                                T(Tpageind)=gtime(line_pos(validlinenum{inpageframe(1)}(1)));
                            end
                        end
                        clear frame_data dtime gtime pixbin linestart_framenum linestop_framenum linestart_pos linestop_pos tempdata;
                        %data information
                        f_name=fieldnames(info);
                        for f_idx=1:length(f_name)
                            obj.data(data_end_pos).metainfo.(f_name{f_idx})=info.(f_name{f_idx});
                        end
                        obj.data(data_end_pos).datainfo.bin_t=dtime_bin;
                        obj.data(data_end_pos).datainfo.X=0:1:(pixel_per_line-1)*1;
                        obj.data(data_end_pos).datainfo.Y=0:1:(line_per_frame-1)*1;
                        obj.data(data_end_pos).datainfo.Z=Zslice;
                        obj.data(data_end_pos).datainfo.t=t;
                        obj.data(data_end_pos).datainfo.dt=t(2)-t(1);
                        obj.data(data_end_pos).datainfo.dX=double(1);
                        obj.data(data_end_pos).datainfo.dY=double(1);
                        obj.data(data_end_pos).datainfo.dZ=double(1);
                        %obj.data(data_end_pos).datainfo.note='';
                        obj.data(data_end_pos).datainfo.T_acquisition=info.setup_info.SP_COL_T;
                        obj.data(data_end_pos).datainfo.last_change=datestr(now);
                        obj.data(data_end_pos).datainfo.data_idx=obj.current_data;
                        obj.data(data_end_pos).dataname=info.file_info.Title;
                        obj.data(data_end_pos).datainfo.T=T;
                        obj.data(data_end_pos).datainfo.data_dim=[numel(obj.data(data_end_pos).datainfo.t),...
                            numel(obj.data(data_end_pos).datainfo.X),...
                            numel(obj.data(data_end_pos).datainfo.Y),...
                            numel(obj.data(data_end_pos).datainfo.Z),...
                            numel(obj.data(data_end_pos).datainfo.T)];
                        obj.data(data_end_pos).datatype=obj.get_datatype;
                        delete(waitbar_handle);       % DELETE the waitbar; don't try to CLOSE it.
                        status=1;
                end
            case 'Cancel'
                message=sprintf('%s\nIncorrect file information\nLoading Cancelled\n',message);
            otherwise
                message=sprintf('%s\nIncorrect file information\nLoading Cancelled\n',message);
        end
    else
        fprintf('unable to open data file\n');
    end
catch exception
    message=sprintf('%s\n',exception.message);
    if exist('waitbar_handle','var')&&ishandle(waitbar_handle)
        delete(waitbar_handle);
    end
end