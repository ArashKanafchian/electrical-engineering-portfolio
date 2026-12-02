function verify_demos()
%VERIFY_DEMOS Run the MATLAB examples and integrate both Simulink models.
oldVisibility = get(groot, 'DefaultFigureVisible');
cleanup = onCleanup(@() set(groot, 'DefaultFigureVisible', oldVisibility));
set(groot, 'DefaultFigureVisible', 'off');
verifySingleTarget();
verifyNoiseSweep();
verifyTwoTargets();
music_note_detection();
verifyRlc();
verifySuspension();
fprintf('All signal processing and system simulation checks passed.\n');
end

function verifySingleTarget()
radar_single_target;
assert(abs(v_est_kmh-v_kmh) < 1e-8 && abs(R_est_km-R/1000) < 1e-8);
end

function verifyNoiseSweep()
radar_noise_sensitivity;
assert(all(isfinite(v_errors)) && all(isfinite(R_errors)));
end

function verifyTwoTargets()
radar_two_targets;
assert(max(abs([v1_est-v1_kmh, v2_est-v2_kmh])) < 1e-8);
assert(max(abs([R1_est-R1/1000, R2_est-R2/1000])) < 1e-8);
end

function verifyRlc()
rlc_step_response;
assert(err < 1e-5);
output = sim('rlc_circuit', 'ReturnWorkspaceOutputs', 'on');
response = output.y_sim;
t = response.Time;
expected = 1 - 1.5*exp(-t) + 0.5*exp(-3*t);
assert(max(abs(response.Data - expected)) < 0.005);
end

function verifySuspension()
suspension_impulse_response;
output = sim('car_suspension', 'ReturnWorkspaceOutputs', 'on');
response = output.y_sim;
t = max(response.Time-0.001, 0);
expected = 1 - exp(-t) + t.*exp(-t);
assert(max(abs(response.Data - expected)) < 0.005);
end
