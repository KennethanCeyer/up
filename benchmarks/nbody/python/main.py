
import math
PI = 3.141592653589793
SM = 4.0 * PI * PI
DPY = 365.24
def main():
    b = [
        [0.0,0.0,0.0,0.0,0.0,0.0,SM],
        [4.84143144246472090e+00,-1.16032004402742839e+00,-1.03622044471123109e-01,1.66007664274403694e-03*DPY,7.69901118419740425e-03*DPY,-6.90460016972063023e-05*DPY,9.54791938424326609e-04*SM],
        [8.34336671824457987e+00,4.12479856412430479e+00,-4.03523417114321381e-01,-2.76742510726862411e-03*DPY,4.99852801234917238e-03*DPY,2.30417297573763929e-05*DPY,2.85885980666130812e-04*SM],
        [1.28943695621391310e+01,-1.51111514016986312e+01,-2.23307578892655734e-01,2.96460137564761618e-03*DPY,2.37847173959480950e-03*DPY,-2.96589568540237556e-05*DPY,4.36624404335156298e-05*SM],
        [1.53796971148509165e+01,-2.59193146099879641e+01,1.79258772950371181e-01,2.68067772490389322e-03*DPY,1.62824170038242295e-03*DPY,-9.51592254519715870e-05*DPY,5.15138902046611451e-05*SM],
    ]
    px = sum(x[3]*x[6] for x in b); py = sum(x[4]*x[6] for x in b); pz = sum(x[5]*x[6] for x in b)
    b[0][3] = -px/SM; b[0][4] = -py/SM; b[0][5] = -pz/SM
    sqrt = math.sqrt
    def energy():
        e = 0.0
        for i in range(5):
            bi = b[i]
            e += 0.5*bi[6]*(bi[3]*bi[3]+bi[4]*bi[4]+bi[5]*bi[5])
            for j in range(i+1, 5):
                bj = b[j]
                dx=bi[0]-bj[0]; dy=bi[1]-bj[1]; dz=bi[2]-bj[2]
                e -= (bi[6]*bj[6])/sqrt(dx*dx+dy*dy+dz*dz)
        return e
    print(f"{energy():.9f}")
    pairs = [(b[i], b[j]) for i in range(5) for j in range(i+1, 5)]
    for _ in range(5000000):
        for bi, bj in pairs:
            dx=bi[0]-bj[0]; dy=bi[1]-bj[1]; dz=bi[2]-bj[2]
            dSq = dx*dx+dy*dy+dz*dz
            mag = 0.01/(dSq*sqrt(dSq))
            bi[3]-=dx*bj[6]*mag; bi[4]-=dy*bj[6]*mag; bi[5]-=dz*bj[6]*mag
            bj[3]+=dx*bi[6]*mag; bj[4]+=dy*bi[6]*mag; bj[5]+=dz*bi[6]*mag
        for bi in b:
            bi[0]+=0.01*bi[3]; bi[1]+=0.01*bi[4]; bi[2]+=0.01*bi[5]
    print(f"{energy():.9f}")
main()
