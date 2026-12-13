
using System;
struct Body { public double x, y, z, vx, vy, vz, mass; }
class Program {
    const double PI = 3.141592653589793, SM = 4.0 * PI * PI, DPY = 365.24;
    static void Offset(Body[] b) {
        double px = 0, py = 0, pz = 0;
        for (int i = 0; i < b.Length; i++) { px += b[i].vx * b[i].mass; py += b[i].vy * b[i].mass; pz += b[i].vz * b[i].mass; }
        b[0].vx = -px / SM; b[0].vy = -py / SM; b[0].vz = -pz / SM;
    }
    static void Advance(Body[] b, double dt) {
        for (int i = 0; i < b.Length; i++) {
            for (int j = i + 1; j < b.Length; j++) {
                double dx = b[i].x - b[j].x, dy = b[i].y - b[j].y, dz = b[i].z - b[j].z;
                double dSq = dx*dx + dy*dy + dz*dz;
                double mag = dt / (dSq * Math.Sqrt(dSq));
                b[i].vx -= dx * b[j].mass * mag; b[i].vy -= dy * b[j].mass * mag; b[i].vz -= dz * b[j].mass * mag;
                b[j].vx += dx * b[i].mass * mag; b[j].vy += dy * b[i].mass * mag; b[j].vz += dz * b[i].mass * mag;
            }
        }
        for (int i = 0; i < b.Length; i++) { b[i].x += dt * b[i].vx; b[i].y += dt * b[i].vy; b[i].z += dt * b[i].vz; }
    }
    static double Energy(Body[] b) {
        double e = 0.0;
        for (int i = 0; i < b.Length; i++) {
            e += 0.5 * b[i].mass * (b[i].vx*b[i].vx + b[i].vy*b[i].vy + b[i].vz*b[i].vz);
            for (int j = i + 1; j < b.Length; j++) {
                double dx = b[i].x - b[j].x, dy = b[i].y - b[j].y, dz = b[i].z - b[j].z;
                e -= (b[i].mass * b[j].mass) / Math.Sqrt(dx*dx + dy*dy + dz*dz);
            }
        }
        return e;
    }
    static void Main() {
        Body[] b = new Body[] {
            new Body{mass=SM},
            new Body{x=4.84143144246472090e+00,y=-1.16032004402742839e+00,z=-1.03622044471123109e-01,vx=1.66007664274403694e-03*DPY,vy=7.69901118419740425e-03*DPY,vz=-6.90460016972063023e-05*DPY,mass=9.54791938424326609e-04*SM},
            new Body{x=8.34336671824457987e+00,y=4.12479856412430479e+00,z=-4.03523417114321381e-01,vx=-2.76742510726862411e-03*DPY,vy=4.99852801234917238e-03*DPY,vz=2.30417297573763929e-05*DPY,mass=2.85885980666130812e-04*SM},
            new Body{x=1.28943695621391310e+01,y=-1.51111514016986312e+01,z=-2.23307578892655734e-01,vx=2.96460137564761618e-03*DPY,vy=2.37847173959480950e-03*DPY,vz=-2.96589568540237556e-05*DPY,mass=4.36624404335156298e-05*SM},
            new Body{x=1.53796971148509165e+01,y=-2.59193146099879641e+01,z=1.79258772950371181e-01,vx=2.68067772490389322e-03*DPY,vy=1.62824170038242295e-03*DPY,vz=-9.51592254519715870e-05*DPY,mass=5.15138902046611451e-05*SM}
        };
        Offset(b);
        Console.WriteLine($"{Energy(b):F9}");
        for (int i = 0; i < 5000000; i++) Advance(b, 0.01);
        Console.WriteLine($"{Energy(b):F9}");
    }
}
