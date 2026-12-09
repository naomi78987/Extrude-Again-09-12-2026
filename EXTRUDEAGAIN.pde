//EXTRUDE AGAIN
//Conical torus generator that uses a hexagon as a base and draws five lines to a point forming triangles as it does.
//To change view between flat and 3D, press " V ".
//To save the vector image as .svg, press " S ".

String FILE_NAME = "breastright";
//All lenghts in mm
float X     = 50;   // Base of the first triangle
float H     = 100;   // Height of the top point
float L     = 70;   // The distance between the base triangle and the top point, as calculated from the base pentagonal plane.
float T     = 2;    // FACTOR: T * D = The distance between the tip of the torus and the top point, as a factor based on D.
float M     = 0.5;    // The reach of the middle. 1 is halfway between L and T, for wider forms increase number, for slimmer form decrease number.
//To make an overhanging top point, make both L and T negative numbers.

float MARGIN = 10;      
boolean FIT_SCREEN = true; 
float SCREEN_K = 3.78;       
boolean show3D = false;

PVector[] N = new PVector[6];
PVector A, B, C, D, F, O;
float d, rB, rC, rD, sOB, sOC, sOD, gap;
float netW, netH, offX, offY;

//CALCULATE TORUS
void compute() {
  d  = L;
  rB = sqrt(sq(X / 2) + d * d);
  rD = T * d;
  rC = M * (rB + rD) / 2;

  float thB = atan2(-d, X / 2);
  float thC = (thB + HALF_PI) / 2;

  A = new PVector(-X / 2, 0);
  B = new PVector( X / 2, 0);
  C = new PVector(rC * cos(thC), d + rC * sin(thC));
  D = new PVector(0, d + rD);
  F = new PVector(-C.x, C.y);
  O = new PVector(0, d, H);

  sOB = sqrt(rB * rB + H * H);
  sOC = sqrt(rC * rC + H * H);
  sOD = sqrt(rD * rD + H * H);
  float bc = PVector.dist(B, C), cd = PVector.dist(C, D);

  float th1 = degrees(acos((2 * sOB * sOB - X * X) / (2 * sOB * sOB)));
  float th2 = degrees(acos((sOB * sOB + sOC * sOC - bc * bc) / (2 * sOB * sOC)));
  float th4 = degrees(acos((sOC * sOC + sOD * sOD - cd * cd) / (2 * sOC * sOD)));
  gap = 360 - (th1 + 2 * th2 + 2 * th4);

  float[] ang = { -90 - th1 / 2, -90 + th1 / 2, -90 + th1 / 2 + th2,
                  -90 + th1 / 2 + th2 + th4, -90 - th1 / 2 - th2 - th4, -90 - th1 / 2 - th2 };
  float[] len = { sOB, sOB, sOC, sOD, sOD, sOC };
  for (int i = 0; i < 6; i++) {
    N[i] = new PVector(len[i] * cos(radians(ang[i])), -len[i] * sin(radians(ang[i])));
  }

  float minX = 0, maxX = 0, minY = 0, maxY = 0;
  for (PVector p : N) {
    minX = min(minX, p.x); maxX = max(maxX, p.x);
    minY = min(minY, p.y); maxY = max(maxY, p.y);
  }
  netW = maxX - minX + 2 * MARGIN;
  netH = maxY - minY + 2 * MARGIN;
  offX = MARGIN - minX;
  offY = MARGIN - minY;

  println("sides on the plane (mm):");
  println("  Base side " + nf(X, 0, 2));
  println("  Middle sides " + nf(bc, 0, 2));
  println("  Pointed sides " + nf(cd, 0, 2));
  println("Spokes that lead to the top point: Between base and middle: " + nf(sOB, 0, 1) + ", between middle and tip: " + nf(sOC, 0, 1) + ", between the tips: " + nf(sOD, 0, 1) + " mm,  gap bvetween the tip triangles: " + nf(gap, 0, 1) + " degrees");
  println("net size: " + nf(netW, 0, 1) + " x " + nf(netH, 0, 1) + " mm");
  if (gap < 0) println("NEGATIVE GAP: the shape is drawn over itself. Please change your variables.");
}

void settings() {
  compute();
  if (FIT_SCREEN) {
    SCREEN_K = min(0.9 * displayWidth / netW, 0.85 * displayHeight / netH);
  }
  size(max(400, round(netW * SCREEN_K)), max(400, round(netH * SCREEN_K)), P3D);
}

void setup() {
}

void draw() {
  if (show3D) draw3D(); else drawNet(g, SCREEN_K);
}

void keyPressed() {
  if (key == 'v') show3D = !show3D;
  if (key == 's') {                     
    float pxmm = 300 / 25.4;
    PGraphics pg = createGraphics(round(netW * pxmm), round(netH * pxmm));
    pg.beginDraw();
    drawNet(pg, pxmm);
    pg.endDraw();
    saveSVG(FILE_NAME + ".svg");
    println("saved " + FILE_NAME + ".svg");
  }
}

String f(float v) { return String.format(java.util.Locale.US, "%.3f", v); }
String pt(PVector p) { return f(p.x + offX) + "," + f(p.y + offY); }

void saveSVG(String name) {
  PVector Z = new PVector(0, 0);            
  ArrayList<String> s = new ArrayList<String>();
  s.add("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + f(netW) + "mm\" height=\"" + f(netH) +
        "mm\" viewBox=\"0 0 " + f(netW) + " " + f(netH) + "\">");

  
  s.add("<path id=\"cut\" fill=\"none\" stroke=\"#ff0000\" stroke-width=\"0.1\" d=\"M " + pt(Z) +
        " L " + pt(N[3]) + " L " + pt(N[2]) + " L " + pt(N[1]) + " L " + pt(N[0]) +
        " L " + pt(N[5]) + " L " + pt(N[4]) + " Z\"/>");


  int[] inner = { 0, 1, 2, 5 };
  String fold = "";
  for (int i : inner) fold += "M " + pt(Z) + " L " + pt(N[i]) + " ";
  s.add("<path id=\"fold\" fill=\"none\" stroke=\"#0000ff\" stroke-width=\"0.1\" d=\"" + fold + "\"/>");

  s.add("</svg>");
  saveStrings(name, s.toArray(new String[0]));
}

void drawNet(PGraphics pg, float k) {
  pg.background(255);
  pg.pushMatrix();
  pg.scale(k);
  pg.translate(offX, offY);
  pg.stroke(0); pg.strokeWeight(0.2);


  int[][] tri = { {0,1}, {1,2}, {2,3}, {5,0}, {4,5} };
  for (int t = 0; t < 5; t++) {
    PVector a = N[tri[t][0]], b = N[tri[t][1]];
    pg.triangle(0, 0, a.x, a.y, b.x, b.y);
  }
  pg.popMatrix();
}

void v(PVector p, float h) { vertex(p.x, -h, p.y - 25); }

void draw3D() {
  background(#F6F0EC);
  translate(width / 2, height / 2 + 40, 0);
  scale(SCREEN_K * 0.6);
  rotateX(-0.6);
  rotateY(map(mouseX, 0, width, -PI, PI));
  stroke(0); strokeWeight(0.2);
  PVector[][] tris = { {A,B}, {B,C}, {C,D}, {D,F}, {F,A} };
  for (int t = 0; t < 5; t++) {
    beginShape(TRIANGLES);
    v(O, H); v(tris[t][0], 0); v(tris[t][1], 0);
    endShape();
  }
}
