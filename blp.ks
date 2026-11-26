set STEERINGMANAGER:MAXSTOPPINGTIME to 15.
set STEERINGMANAGER:PITCHPID:KD to 1.
set STEERINGMANAGER:YAWPID:KD to 1.
set landingZone to latlng(-0.556128,-88.461235). //Target
lock lngoff to (landingZone:lng - addons:tr:impactpos:lng) * 10472.
lock latoff to (landingZone:lat - addons:tr:impactpos:lat) * 10472.
sas off.
rcs on.
toggle ag7. //Turn off all engines, but left the center
toggle ag6. //Turn on two aditional engines
lock steering to heading(-landingZone:heading, 5).
wait 10.
lock throttle to 1.
print lngoff.
print latoff.

until latoff < 3000 {
  when lngoff < -1 then {  
    lock steering to heading(-landingZone:heading-10, 5).
    preserve.
  }

  when lngoff > 1 then {
    lock steering to heading(-landingZone:heading+10, 5).
    preserve.
  }

  clearscreen.
  print lngoff.
  print latoff.
  wait 0.1.
}

clearscreen.
toggle ag6.
lock throttle to 0.5.
wait until latoff < 200.
lock throttle to 0.
wait 2.
toggle brakes.
print lngoff.
print latoff.

wait until throttle = 0.
unlock steering.
unlock throttle.
wait 1.
print "Bb completed!".
rcs on.
set rm to 1.
switch to 0.
run llp.