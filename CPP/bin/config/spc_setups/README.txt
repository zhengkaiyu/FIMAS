B&H setup presets
=================

Drop Becker & Hickl setup files (.set) here to make them selectable in FIMAS,
under  Live && Acquisition -> Acquisition -> Setup.

A .set is a full SPCM parameter set (CFD, SYNC, TAC, ADC resolution, macro-time
clock, mode, ...). To create one: configure the module in SPCM, then Save Setup
(SPCM writes a .set). Copy that .set into this folder (its name becomes the
label, e.g. "FLIM_256_fast.set" -> "FLIM_256_fast").

Selecting a preset makes FIMAS load its parameters before arming (via
SPC_read_parameters_from_inifile); FIMAS then overrides only the scan-geometry
fields (image size, ADC bins, collect time). Choose "(module current)" to keep
whatever the module is already set to, and use the "System parameters..." editor
to tweak individual values live.

NOTE: the module INIT file for SPC_init is the separate spcm.ini (the "SPCM ini"
field), not a .set.
