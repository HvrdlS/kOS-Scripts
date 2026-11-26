clearscreen.
wait 0.
set TargetAp to 360000.
set max_acc to ship:maxthrust/ship:mass.
set i to time:seconds.
set t to i.
set n to 1.
set pos to (positionat(ship, t) - body:position):mag - body:radius.
lock steering to prograde.
wait 0.1.
until pos <= TargetAp {
   wait 0.
   clearscreen.
   set n to n+1.
   set t to i + n.
   set pos to (positionat(ship, t) - body:position):mag - body:radius.
   print n.
   print t.
   print pos.
   wait 0.001.
}

wait 0.1.
print "Altitude on start of burn: " + pos.
set upvec to (positionat(ship,t)-body:position):normalized.
set xcl to vxcl(upvec,velocityat(ship,t):orbit):normalized.
set TargetVel to sqrt(body:mu / (TargetAp+body:radius)).
set FutureVel to velocityat(ship, t):orbit:mag.
set Veldif to TargetVel - FutureVel.
set FutureVec to velocityat(ship, t):orbit.
set TargetVec to xcl*TargetVel.
set burnvec to TargetVec - FutureVec.
set burnlenght to Veldif/max_acc.
set starttime to burnlenght/2.
print "Lenght of burn: " + burnlenght.
print "Difference of velocities: " + Veldif.
print "TargetVel: " + TargetVel.
print upvec.
print xcl.
print FutureVec.
print TargetVec.
print burnvec.
lock tim to time:seconds.
until tim>t-10 {
   clearscreen.
   print tim.
   print t.
   wait 1.
}

set burnvec to TargetVec - FutureVec.
lock steering to burnvec.
set ship:control:fore to 1.
wait 9.
set ship:control:fore to 0.
wait 1.
lock throttle to 0.01.
wait 1.
lock throttle to 1.
print "Burn started!".
lock curvel to ship:velocity:orbit:mag.
until curvel > TargetVel {
   wait 0.
   clearscreen.
   set burnvec to TargetVec - FutureVec.
   wait 0.01.
}

lock throttle to 0.
set ship:control:fore to -1.
wait 1.
set ship:control:fore to 0.
print "Burn completed!".
print "Orbit parameters:" + "Apoapsis:" + ship:apoapsis + "M" +  " Periapsis:" + ship:periapsis + "M".