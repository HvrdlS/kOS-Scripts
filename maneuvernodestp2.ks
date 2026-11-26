set TargetAp to 700000 + body:radius.
set ap to ship:apoapsis + body:radius.
set smja to (TargetAp+ap)/2.
set t to time:seconds+420.
set TargetSpeed to sqrt(body:mu*((2/ap)-(1/smja))).
set FutureSpeed to velocityat(ship, t):orbit:mag.
set veldif to TargetSpeed-FutureSpeed.
set max_acc to ship:maxthrust/ship:mass.
set burnlenght to veldif/max_acc.
print "Burn lenght: " + burnlenght + "Seconds".
print "TargetVel: " + TargetSpeed.
print "Velocities difference: " + veldif.
lock steering to prograde.
set starttime to burnlenght/2.
lock w to t-time:seconds.
until w < starttime+10 {
    clearscreen.
    print w.
    wait 1.
}

set ship:control:fore to 1.
wait 9.
set ship:control:fore to 0.
wait 1.
lock throttle to 0.01.
wait 1.
lock throttle to 1.
print "Burn started!".
wait until ship:apoapsis > TargetAp-body:radius.
lock throttle to 0.
set ship:control:fore to 1.
wait 1.
set ship:control:fore to 0.
print "Burn completed".
print "Orbit parameters:" + "Apoapsis:" + ship:apoapsis + "M" +  " Periapsis:" + ship:periapsis + "M".