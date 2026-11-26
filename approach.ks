//Устанавливаем цель
set Target TO vessel("Iss").
rcs on.

//Вектор на цель
lock TargetVector TO Target:ORBIT:POSITION-SHIP:ORBIT:POSITION.
//Вектор относительной скорости
lock RelativeVelocity TO SHIP:VELOCITY:ORBIT-Target:VELOCITY:ORBIT.

//Выполняем в цикле до сближения на 300м
until (TargetVector:MAG<300)
{
    //Скорость сближения должна быть примерно равна расстоянию / 150 
	SET DesiredVelocityVector TO TargetVector/150.
	//Но не более 40 м/с
	IF (DesiredVelocityVector:MAG>40)
	{
		SET DesiredVelocityVector TO DesiredVelocityVector:NORMALIZED*30.
	}
	//Коррекционный вектор, прицеливаемся вдоль него
	SET CorrectionVector TO DesiredVelocityVector - RelativeVelocity.
	LOCK STEERING TO CorrectionVector.
	// Если прицелились +- 1град, то прожиг
	IF (VANG(CorrectionVector,SHIP:FACING:FOREVECTOR)<1)
	{
		set ship:control:fore TO MIN(CorrectionVector:MAG/10, 1).
	}
	ELSE
	{
		set ship:control:fore TO 0.
	}
	//выводим относ. скорость и расстояние на экран
	clearscreen.
	print "Approach Velocity: " + VDOT(RelativeVelocity,TargetVector:NORMALIZED).
	print "Target Distance: " + TargetVector:MAG.
}
//Если есть сближение на 300м
//выключаем тягу, прицеливаемся против вектора относительной скорости
//ждем 10 сек.
set ship:control:fore TO 0.
LOCK STEERING TO RelativeVelocity.
WAIT 10.
//гасим относительную скорость почти в 0.
UNTIL (RelativeVelocity:MAG<0.4)
{
	set ship:control:fore TO -1.
}

//Сближение выполнено, гашение относительной скорости выполнено, можно переходить к стыковке
set ship:control:fore TO 0.
UNLOCK STEERING.
SET SHIP:CONTROL:PILOTMAINTHROTTLE TO 0.
clearscreen.
print "Approach complete.".
run dock.ks.