%% Advanced Concepts for Positioning and Navigation
%% Exercise 3: Ambiguity Resolution and Integrity
%% Leeya Don Koithara (10048468)

close all;
clc;
clear;
format long;

%% Task 1 : Linear Combination 

%% Part 1.a Melbourne-Wubbena Combination 
MW_comb()

%% Part 2.b : Ionospheric Refraction (I1,2) and Wavelength (λ1,2)
geometry_preserving()

%% Task 2 : Ambiguity Resolution

%% Part 2.a : Elliptical search
elliptical_search_space_rounded_method()
elliptical_rectangle_search_space_rounded_method()

%% Part 2.b : Float solution to Fixed Solution
fixed_solution()

%% Part 2.c : Eliptical-Rectangular search

elliptical_search_space_sigma_fara()
elliptical_rectangle_search_space_sigma_fara()