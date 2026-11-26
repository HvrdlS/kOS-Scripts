set STEERINGMANAGER:MAXSTOPPINGTIME to 15.
set STEERINGMANAGER:PITCHPID:KD to 1.
set STEERINGMANAGER:YAWPID:KD to 1.
set rm to 1.
set landingZone to vessel("Land In One Piece"):geoposition. //Target
lock lngoff to (landingZone:lng - addons:tr:impactpos:lng) * 10472.
lock latoff to (landingZone:lat - addons:tr:impactpos:lat) * 10472.
sas off.
rcs on.
toggle ag7. //Turn off all engines, but left the center
toggle ag6. //Turn on two aditional engines
lock steering to heading(-landingZone:heading, 179).
wait 10.
lock throttle to 1.
print lngoff.
print latoff.

until latoff < 6000 {
  if lngoff < -20 {  
    lock steering to heading(-landingZone:heading-13, 179).
  }

  if lngoff > 20 {
    lock steering to heading(-landingZone:heading+13, 179).
  } 
}

toggle ag6.
wait until latoff < 2000.
lock throttle to 0.
wait 2.
toggle brakes.

wait until throttle = 0.
unlock steering.
unlock throttle.
wait 3.
print "Bb completed!".
rcs on.
set rm to 1.
switch to 0.
run li.