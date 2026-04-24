module ans_modulation_globals
  implicit none

  ! ==========================
  ! Simulation control
  ! ==========================
  integer :: nstep, nlast, nprint
  real(kind=8) :: dt

  ! ==========================
  ! Heart-rate state variables
  ! ==========================
  real(kind=8) :: tduration      ! Current cardiac cycle duration (s)
  real(kind=8) :: tduration_new  ! Updated cardiac cycle duration (s)
  real(kind=8) :: hr             ! Current HR in beats per second (1 / tduration)
  real(kind=8) :: hr_new1        ! HR at the current step
  real(kind=8) :: hr_new2        ! HR after one update step
  real(kind=8) :: hr0            ! Initial HR

  ! ==========================
  ! Neuromodulation parameters
  ! ==========================
  real(kind=8) :: miu_hr         ! Target HR (beats per second)
  real(kind=8) :: niu_s_hr       ! SNS response slope
  real(kind=8) :: niu_p_hr       ! PSNS response slope
  real(kind=8) :: ns_hr          ! SNS activity level
  real(kind=8) :: np_hr          ! PSNS activity level

  real(kind=8) :: aneuhr_hr      ! SNS gain
  real(kind=8) :: bneuhr_hr      ! PSNS gain
  real(kind=8) :: cneuhr_hr      ! Baseline offset
  real(kind=8) :: eneuhr_hr      ! Neuromodulated equilibrium HR
  real(kind=8) :: tneuhr_hr      ! Time constant in time steps
end module ans_modulation_globals


program heart_rate_modulation_only
  use ans_modulation_globals
  implicit none

  call parameterset()

  do nstep = 1, nlast
    call neuro_hr()
    call update_data()
    call output_data()
  end do

end program heart_rate_modulation_only


! ================================================================
! Heart-rate neuromodulation
! This subroutine updates HR using SNS/PSNS activity and a first-
! order relaxation equation solved by a Runge-Kutta-style step.
! ================================================================
subroutine neuro_hr()
  use ans_modulation_globals
  implicit none

  real(kind=8) :: k1, k2, k3, k4

  ! Target HR: 1.25 beats/s = 75 bpm.
  ! If you want 78 bpm exactly, use 1.30 instead.
  miu_hr = 1.25d0

  ! Positive slope here increases SNS activity when HR is below target.
  ! Negative slope here increases PSNS activity when HR is above target.
  niu_s_hr = 7.0d0
  niu_p_hr = -7.0d0

  ! During the initial phase, autonomic activity is fixed.
  if (nstep < 400000) then
    ns_hr = 0.5d0
    np_hr = 0.5d0
  else
    ns_hr = 1.0d0 / (1.0d0 + (hr_new1 / miu_hr) ** niu_s_hr)
    np_hr = 1.0d0 / (1.0d0 + (hr_new1 / miu_hr) ** niu_p_hr)
  end if

  ! Effective modulation weights and baseline term.
  aneuhr_hr = 1.0d0
  bneuhr_hr = 1.0d0
  cneuhr_hr = 1.333d0
  tneuhr_hr = 500000.0d0

  ! Neuromodulated equilibrium HR.
  eneuhr_hr = aneuhr_hr * ns_hr - bneuhr_hr * np_hr + cneuhr_hr

  ! Before the perturbation onset, keep HR unchanged.
  if (nstep < 400000) then
    hr_new2 = hr_new1
    tduration_new = 1.0d0 / hr_new2
  else
    ! One-step numerical update.
    ! Note: this follows the logic in the extracted original code.
    k1 = dt * (-hr_new1 + eneuhr_hr) / tneuhr_hr
    k2 = dt * (-(hr_new1 + 0.5d0 * k1) + eneuhr_hr) / tneuhr_hr
    k3 = dt * (-(hr_new1 + 0.5d0 * k2) + eneuhr_hr) / tneuhr_hr
    k4 = dt * (-(hr_new1 + k3) + eneuhr_hr) / tneuhr_hr

    hr_new2 = hr_new1 + (k1 + 2.0d0 * k2 + 2.0d0 * k3 + k4) / 6.0d0
    tduration_new = 1.0d0 / hr_new2
  end if

end subroutine neuro_hr


! ================================================================
! Update variables for the next time step.
! ================================================================
subroutine update_data()
  use ans_modulation_globals
  implicit none

  tduration = tduration_new
  hr_new1   = 1.0d0 / tduration_new
  hr        = hr_new1

end subroutine update_data


! ================================================================
! Write outputs to plain text files.
! Files created:
!   - Tduration.dat
!   - Neuro_HR.dat
! ================================================================
subroutine output_data()
  use ans_modulation_globals
  implicit none

  real(kind=8) :: time

  if (nstep == 1) then
    open (8,  file='Tduration.dat', status='replace')
    open (10, file='Neuro_HR.dat', status='replace')

    write (8, '(A)')  'Time Tduration Tduration_new HR HR_new1 HR_new2'
    write (10,'(A)')  'Time ns_hr np_hr SNS_term PSNS_term EneuHR_hr'
  end if

  time = dt * dble(nstep)

  if (mod(nstep, nprint) == 0 .or. nstep == 1) then
    write (8,  '(6f16.8)') time, tduration, tduration_new, hr, hr_new1, hr_new2
    write (10, '(6f16.8)') time, ns_hr, np_hr, aneuhr_hr * ns_hr, bneuhr_hr * np_hr, eneuhr_hr
  end if

end subroutine output_data


! ================================================================
! Set simulation parameters and initial conditions.
! ================================================================
subroutine parameterset()
  use ans_modulation_globals
  implicit none

  real(kind=8) :: dx, crno, c_wave

  ! Output every nprint steps.
  nprint = 100

  ! Total number of time steps.
  ! Original extracted code used 1,800,000 steps.
  nlast = 1800000

  ! Initial cardiac cycle duration: 0.6 s = 100 bpm.
  tduration     = 0.6d0
  tduration_new = tduration
  hr            = 1.0d0 / tduration
  hr0           = hr
  hr_new1       = hr
  hr_new2       = hr

  ! Time-step setting inherited from the original model.
  dx     = 0.001d0
  crno   = 0.5d0
  c_wave = 10.0d0
  dt     = dx * crno / c_wave

end subroutine parameterset
