set TargetAp to 1400000 + body:radius.
set Pe to ship:apoapsis + body:radius.
set smja to (TargetAp+Pe)/2.
set TargetSpeed to sqrt(body:mu*((2/Pe)-(1/smja))).
set nodetime to eta:apoapsis + time:seconds.
set velatPe to velocityat(ship, nodetime):orbit:mag.
set needspeed to TargetSpeed-velatPe.
set max_acc to ship:maxthrust/ship:mass.
set burnlenght to needspeed/max_acc.
print TargetSpeed.
print velatPe.
print needspeed.
print burnlenght.
lock steering to prograde.
until eta:apoapsis < burnlenght/2+10 {
    clearscreen.
    print eta:apoapsis.
    wait 1.
}

set ship:control:fore to 1.
lock curvel to ship:velocity:orbit:mag.
set ourvel to ship:velocity:orbit:mag.
set needvel to ourvel+needspeed.
wait 9.
set ship:control:fore to 0.
lock throttle to 0.01.
wait 1.
lock throttle to 1.
print "Burn started!".
wait until curvel>needvel-10.
lock throttle to 0.01.
wait 1.
lock throttle to 0.
set ship:control:fore to -1.
wait 1.
set ship:control:fore to 0.
print "Orbit parameters:" + "Apoapsis:" + ship:apoapsis + "M" +  " Periapsis:" + ship:periapsis + "M".