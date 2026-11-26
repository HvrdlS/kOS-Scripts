wait 0.
set TargetAp to Duna:apoapsis + Sun:radius.
set b to body("Sun").
wait until eta:apoapsis < 15.
set ship:control:fore to 1.

wait until eta:apoapsis < 10.
set ship:control:fore to 0.
lock throttle to 0.01.
wait 1.
lock throttle to 1.

wait until ship:orbit:apoapsis > TargetAp.
lock throttle to 0.