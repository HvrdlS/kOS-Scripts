set STEERINGMANAGER:MAXSTOPPINGTIME to 15.
set STEERINGMANAGER:PITCHPID:KD to 1.
set STEERINGMANAGER:YAWPID:KD to 1.
set landingZone to latlng(-0.195836429065209,-74.484855364316). //Target
lock lngoff to (landingZone:lng - addons:tr:impactpos:lng) * 10472.
lock latoff to (landingZone:lat - addons:tr:impactpos:lat) * 10472.
sas off.
rcs on.
toggle ag7. //Turn off all engines, but left the center
toggle ag6. //Turn on two aditional engines
lock steering to heading(landingZone:heading, 1).
wait 10.
lock throttle to 1.
print lngoff.
print latoff.

until lngoff > -1500 {
  if latoff < -20 {  
    lock steering to heading(landingZone:heading-5, 1).
  }

  if latoff > 20 {
    lock steering to heading(landingZone:heading+5, 1).
  } 

  print lngoff.
  print latoff.
}

toggle ag6.
wait until lngoff > -100.
lock throttle to 0.
wait 2.
toggle brakes.

wait until throttle = 0.
unlock steering.
unlock throttle.
wait 3.
print "Bb completed!".
rcs on.
switch to 0.
run lland.