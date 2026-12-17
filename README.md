# Fall26_Team9_mmFlexible Reproducing mmFlexible
The final project of Hunter Weber for Communication Systems. 
Reproduces Figs. 13-15 and Fig. 9(a) of mmFlexible. 

## Requirements
MATLAB R2025b
Signal Processing Toolbox is needed for the authors' released code.
Reproduction code does not use toolboxes except when using released code for comparison. 
No data files are needed. 

## Setup
Download the repo and open the folder in MATLAB. 

## Running 
The function desired_fs_response_map builds the desired map. The function closed_form_delay_phase uses closed-form equations to find the delays and phases. The function fsda_delay_phase uses the FSDA algorithm to find the delays and phases. The function dpa_gain finds the array gain. The function mapping plots the four graphs of Figs. 13-15. The function compare_with runs the reproduced and released functions on the same inputs for comparison. The script compare_with_paper uses compare_with to produce Figs. 13-15 on both the reproduced and released code. The script CommFinal produces Figs. 13-15 on only the reproduced code. The script CommFinal9a reproduces Fig. 9(a) with the addition of the robustness test to user angles. The robustness test is turned off by the flag use_error. Randomness is seeded to allow comparison of results with and without error. The seed may be changed. 

## Runtimes
CommFinal = 2.201109 seconds.
CommFinal9a = 105.610069 seconds.
compare_with_paper = 2.033317 seconds.
