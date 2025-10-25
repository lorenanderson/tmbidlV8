# test RRL equations to correct for Doppler shift difference
import numpy
import math
from pylab import *

restFreq1 = 9183.0*1.e6
restFreq2 = 9812.0*1.e6
foo = range(1,300)

#restFreq1 = 8000.0*1.e6
#restFreq2 = 8100.0*1.e6
#foo = [300,1000,3000,5000,7500,10000,20000,30000,50000]

rvsys = numpy.array(foo)

#rvsys = numpy.array([37.103680])
#rvsys = numpy.array([1.e5])
#rvsys = numpy.array([1,10,100,1000,10000,100000])

clight = 299792.46
dx = -12207.031

# orginal
factOld = ( (1.0 - rvsys/clight)/numpy.sqrt(1.0 - (rvsys/clight)**2) - 1.0 )
dopDiffOld = (restFreq2 - restFreq1)*factOld

# new
factNew = -( numpy.sqrt(1.0 - (rvsys/clight)**2)/(1.0 - rvsys/clight) - 1.0 )
dopDiffNew = (restFreq2 - restFreq1)*factNew

deltaDopChan = (dopDiffOld - dopDiffNew)/1.e6

figure()
plot(rvsys, deltaDopChan, 'k')
xlabel('Radial Velocity [km/s]')
ylabel('Doppler Correction (old - new) [MHz]')
savefig('figures/dopplerCorr.eps')

figure()
plot(rvsys, factOld/(rvsys/clight), 'b--', label='Old')
plot(rvsys, factNew/(rvsys/clight), 'g-', label='New')
xlabel('Radial Velocity [km/s]')
ylabel('Doppler Factor / (V/c)')
legend(loc=2)
savefig('figures/dopplerFactor.eps')

show()



# check Doppler derived by dsb, tmb, rf

foo = [0.00001, 0.001, 0.1, 0.5]
beta = numpy.array(foo)

dsb = ( numpy.sqrt(1.0 - beta**2)/(1.0 - beta) - 1 )

tmb = ( (1.0 - beta)/numpy.sqrt(1.0 - beta**2) - 1 )

rf = ( numpy.sqrt(1.0 - beta**2)/(1.0 + beta) - 1 )
