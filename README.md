# ANS Modulation: A Reduced, Concept-Oriented Computational Implementation

This repository contains a simplified Fortran implementation of an **autonomic nervous system (ANS) modulation** module extracted and reorganized from a larger multi-system computational model.

## What this code does

This code demonstrates a simplified autonomic regulation process in which physiological state variables are updated over time according to ANS-related control rules.

In the shared implementation:

- **SNS-related** and **PSNS-related** activity levels are computed from the current system state relative to a reference level.
- These activities contribute to an effective autonomic regulatory state.
- The system state is then updated over time through a first-order relaxation process.

The code is intended as a **reduced and interpretable demonstration** of the ANS modulation logic used in the study.

## Files

- `ans_modulation.f90`: main Fortran source code
- `Tduration.dat`: output file for state update variables
- `Neuro_HR.dat`: output file for autonomic modulation variables

## Model variables

Main variables in the extracted version include:

- `tduration`: system timing variable used in the state update
- `hr`: internal state variable retained in the extracted implementation
- `miu_hr`: reference level used in the modulation rule
- `ns_hr`: sympathetic nervous system (SNS)-related activity
- `np_hr`: parasympathetic nervous system (PSNS)-related activity
- `eneuhr_hr`: effective autonomic regulatory state
- `tneuhr_hr`: time constant of the update process

## How to compile

A standard Fortran compiler such as `gfortran` is required.

```bash
gfortran ans_modulation.f90 -o ans_modulation.out
```

## How to run

```bash
./ans_modulation.out
```

After running, the program will generate:

- `Tduration.dat`
- `Neuro_HR.dat`

## Output description

### `Tduration.dat`

Columns:

1. `Time`
2. `Tduration`
3. `Tduration_new`
4. `HR`
5. `HR_new1`
6. `HR_new2`

### `Neuro_HR.dat`

Columns:

1. `Time`
2. `ns_hr`
3. `np_hr`
4. `SNS_term`
5. `PSNS_term`
6. `EneuHR_hr`

## Notes

- This repository provides a **reduced computational module** designed for sharing and conceptual clarity.
- The shared code is intended to capture the core logic of **ANS modulation modes** in a simplified and interpretable framework.
- This repository is not intended to reproduce the full multi-system physiological model, but to present a standalone implementation of the autonomic regulatory mechanism that can be shared independently.
- The full cardiovascular-system implementation remains beyond the scope of this public release.
- Parameter values are retained close to the extracted internal testing version, with light cleaning and annotation for readability.
- Some variable and output names are retained from the extracted implementation for consistency with the original internal code structure.

## Suggested citation / description

If you use or refer to this code, please describe it as:

> A reduced and concept-oriented Fortran implementation for illustrating ANS modulation modes and their regulatory dynamics, extracted and reorganized from a larger multi-system physiological modeling framework.
