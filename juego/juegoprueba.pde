import gifAnimation.*;
import processing.serial.*;

// ---------------- SERIAL ----------------
Serial puerto;
int fpga_estado  = 0;
int fpga_bases   = 0;
int fpga_strikes = 0;
int fpga_win     = 0;
int fpga_lose    = 0;
//----------------RUNNER ANIMATION----------------------
Gif runH1;
Gif run12;
Gif run23;
Gif run3H;
Gif runH2;
Gif run13;
Gif run2H;
Gif homerun;
int baseActual = 0;
// ---------------- FONDO Y BATEADOR ----------------
Gif fondo;
Gif gifEspera;
Gif gifBateando;
Gif win;
Gif lose;
Gif foul;
Gif out;
Gif bateador3S;
PImage imgListo;
// ---------------- IMAGENES ----------------
PImage bola;
PImage fondoBases;
PImage bateo;
// ---------------- BOLA ----------------
float bolaX = 400;
float bolaY = 280;
float bolaSize = 25;
//------------------estadoanteiror-----------
int estadoAnterior = -1;
int estadoPantalla = 0;
int estadoAnteriorPantalla = -1;
// ---------------- BATEADOR ----------------
int modoBateador = 0;
int timerBateando = 0;
// ---------------- MENSAJES ----------------
String mensaje = "";
int timerMensaje = 0;
int timerPantalla = 0;

//---------------- SETUP ----------------
void setup(){
  size(800,600);
  fondo = new Gif(this,"fondoanimado.gif");
  fondo.play();
  gifEspera = new Gif(this,"esperandobola.gif");
  gifEspera.play();
  gifBateando = new Gif(this,"Personabateando.gif");
  gifBateando.pause();
  win = new Gif(this,"win.gif");
  win.pause();
  lose = new Gif(this,"Lose.gif");
  lose.pause();
  foul = new Gif(this,"FAUL.gif");
  foul.pause();
  out = new Gif(this,"out.gif");
  out.pause();
  bateador3S = new Gif(this,"bateo3s.gif");
  bateador3S.pause();
  runH1 = new Gif(this,"primerabase.gif");
  runH1.pause();
  run12 = new Gif(this,"segundabase.gif");
  run12.pause();
  run23 = new Gif(this,"tercerabase.gif");
  run23.pause();
  run3H = new Gif(this,"cuartabase.gif");
  run3H.pause();
  runH2 = new Gif(this,"dobleprimerbase.gif");
  runH2.pause();
  run13 = new Gif(this,"doblesegundabase.gif");
  run13.pause();
  run2H = new Gif(this,"doblestercerabase.gif");
  run2H.pause();
  homerun = new Gif(this,"homerun.gif");
  homerun.pause();
  imgListo = loadImage("Personabateando.png");
  bola = loadImage("bola.png");
  bateo = loadImage("yabateo.png");
  fondoBases = loadImage("fondobases.png");
  puerto = new Serial(this,"COM5",9600);
  puerto.bufferUntil('\n');
}


void draw(){
  baseActual = fpga_bases;
  leerArduino();
  if(fpga_estado != estadoPantalla){
    estadoPantalla = fpga_estado;
    timerPantalla = millis();
    estadoAnteriorPantalla = -1;
  }
  int estado = fpga_estado;
  image(fondo,0,0,width,height);
//----------------BATEADOR-----------------
  dibujarBateador();
//-----------------MENSAJE-----------------
  if(timerMensaje > 0){
    cajaMensaje(mensaje);
    timerMensaje--;
  }
//----------------ESTADOS----------------------
  switch(estadoPantalla){
  // ---------------- S0 IDLE ----------------
  case 0:
    textoCentro("READY");
  break;
  // ---------------- S1 RESET ----------------
  case 1:
    reiniciarJuego();
  break;
  // ---------------- S2-S22 BOLA ----------------
  case 2: case 3: case 4: case 5: case 6:case 7: case 8:
  case 9: case 10: case 11: case 12: case 13: case 14: 
  case 15: case 16: case 17: case 18: case 19:case 20: 
  case 21: case 22:
    animarBola(estado);
  break;
  // ---------------- S24 LOSE ----------------
  case 24:
      if(estadoAnteriorPantalla != 24){
      lose.play();
      estadoAnteriorPantalla = 24;
    }
      image(lose,0,0,width,height);
    if(millis()-timerPantalla < 3000)
      textoCentro("YOU LOSE");
    else
      textoCentro("PRESS BUTTON TO RESTART");
    return;



  // ---------------- S25 SINGLE ----------------
  case 25:
  
  // primeros 3s → animacion de bateo
  if(millis() - timerPantalla < 1500){
    image(bateador3S,220,height-200,160,220);
    bateador3S.play();
    imageMode(CENTER);
    imageMode(CORNER);
  }
  // despues de 3s → animacion de correr
  else{
    if(baseActual == 0){
      runH1.play();
      image(runH1,0,0,width,height);
     textoCentro("SINGLE");
    } else if(baseActual == 1){
      run12.play();
      image(run12,0,0,width,height);
     textoCentro("SINGLE");
    } else if(baseActual == 2){
      run23.play();
      image(run23,0,0,width,height);
     textoCentro("SINGLE");
    } else if(baseActual == 3){
      run3H.play();
      image(run3H,0,0,width,height);
      
     textoCentro("SINGLE");
    }
  }
  return;
  // ---------------- S26 DOUBLE ----------------
  case 26:
  // primeros 3s → animacion de bateo
  if(millis() - timerPantalla < 1500){
    image(bateador3S,220,height-200,160,220);
     bateador3S.play();
    imageMode(CENTER);
    imageMode(CORNER);
  }
  // despues de 3s → animacion de correr
  else{
    if(baseActual == 0){
      runH2.play();
      image(runH2,0,0,width,height);
      textoCentro("DOUBLE");
    } else if(baseActual == 1){
      run13.play();
      image(run13,0,0,width,height);
      textoCentro("DOUBLE");
    } else if(baseActual == 2){
      run2H.play();
      image(run2H,0,0,width,height);
      textoCentro("DOUBLE");
    } else if(baseActual == 3){
      run3H.play();
      image(run3H,0,0,width,height);
      textoCentro("DOUBLE");
    }
  }
  return;
  // ---------------- S27 HOME RUN ----------------
  case 27:
// primeros 3s → animacion de bateo
  if(millis() - timerPantalla < 1500){
    image(bateador3S,220,height-200,160,220);
    bateador3S.play();
    imageMode(CENTER);
    imageMode(CORNER);
  }
  
  // despues de 3s → animacion de correr
  else{
  
    if(baseActual == 0){
      homerun.play();
      image(homerun,0,0,width,height);
      textoCentro("HOME RUN");
    } 
  }
  return;
  // ---------------- S28 OUT ----------------
  case 28:
  if(millis() - timerPantalla < 1500){
    image(bateador3S,220,height-200,160,220);
    bateador3S.play();
    imageMode(CENTER);
    imageMode(CORNER);
  } else {
  if(estadoAnteriorPantalla != 28){
      out.play();
      estadoAnteriorPantalla = 28;
    }
    image(out,0,0,width,height);
    if(millis() - timerPantalla < 7000){
      textoCentro("OUT");
    }
  }
  return;
  
  // ---------------- S29 FOUL ----------------
  case 29:
  if(millis() - timerPantalla < 1500){
    image(bateador3S, 220,height-200,160,220);
    bateador3S.play();
    imageMode(CENTER);
    imageMode(CORNER);
  } else {
    if(estadoAnteriorPantalla != 29){
      foul.play();
      estadoAnteriorPantalla = 29;
    }
    image(foul,0,0,width,height);
    if(millis() - timerPantalla < 7000){
      textoCentro("FOUL");
    }
  }
  return;
 // ---------------- S30 WIN ----------------
  case 30:
    if(estadoAnteriorPantalla != 30){
      win.play();
      estadoAnteriorPantalla = 30;
    }
    image(win,0,0,width,height);
    if(millis()-timerPantalla >= 3000)
      textoCentro("PRESS BUTTON TO RESTART");
  return;
 // ---------------- S31 s ----------------
  case 31:
   if(millis() - timerPantalla < 1500){
    image(bateador3S,220,height-200,160,220);
    bateador3S.play();
    imageMode(CENTER);
    imageMode(CORNER);
  } else {
  if(millis() - timerPantalla < 7500){
    textoCentro("STRIKE ");
  }
}
  return;
 }
}

//---------------- BATEADOR ----------------


void dibujarBateador(){
  // no dibujar bateador normal cuando está bateando
  if(estadoPantalla == 31 || estadoPantalla == 28 || estadoPantalla == 29 || estadoPantalla == 25 || estadoPantalla == 26 || estadoPantalla == 27){
    return;
  }
  imageMode(CENTER);
  image(gifEspera,280,height-80,160,220); 
  gifEspera.play();
  imageMode(CORNER);
}

//---------------- BOLA ----------------
float targetX, targetY, targetSize;

void animarBola(int estado){
  float progreso;
  // ---------------- PRIMERA TRAYECTORIA (S2-S11) ----------------
  if(estado <= 11){
    progreso = map(estado, 2, 11, 0, 1);
    targetX = lerp(400, 350, progreso);
    targetY = lerp(280, 500, progreso);
  }
  // ---------------- HIT WINDOW (S12-S22) ----------------
  else{
    progreso = map(estado, 12, 22, 0, 1);
    targetX = lerp(350, 310, progreso);
    targetY = lerp(500, 580, progreso);
  }
  targetSize = lerp(10,45, map(estado,2,22,0,1));
  // movimiento suave
  bolaX = lerp(bolaX, targetX, 0.20);
  bolaY = lerp(bolaY, targetY, 0.25);
  bolaSize = lerp(bolaSize, targetSize, 0.15);
  imageMode(CENTER);
  image(bola, bolaX, bolaY, bolaSize, bolaSize);
  imageMode(CORNER);
}
//---------------- REINICIAR ----------------

void reiniciarJuego(){
  baseActual = 0;
  bolaX = 400;
  bolaY = 280;
  bolaSize = 25;
}

//---------------- MENSAJES ----------------

void textoCentro(String t){
  fill(0,180);
  rectMode(CENTER);
  rect(width/2,height/2,420,80);
  fill(255);
  textAlign(CENTER,CENTER);
  textSize(32);
  text(t,width/2,height/2);
}

void cajaMensaje(String msg){
  textoCentro(msg);
}
//---------------- SERIAL (NO CAMBIADO)----------------
void leerArduino() {
  while (puerto.available() > 0) {
    String linea = puerto.readStringUntil('\n');
    if (linea == null) break;
    linea = trim(linea);
    if (linea.length() == 0) continue;
    String[] p = split(linea, ',');
    if (p.length != 5) continue;
    int estado_raw  = int(p[0]);
    int bases_raw   = int(p[1]);
    int strikes_raw = int(p[2]);
    int win_raw     = int(p[3]);
    int lose_raw    = int(p[4]);
    if (estado_raw < 0 || estado_raw > 31) continue;
    fpga_estado  = estado_raw;
    fpga_bases   = bases_raw;
    fpga_strikes = strikes_raw;
    fpga_win     = win_raw;
    fpga_lose    = lose_raw;
    println("estado: " + fpga_estado +
            " | bases: " + fpga_bases +
            " | strikes: " + fpga_strikes +
            " | win: " + fpga_win +
            " | lose: " + fpga_lose);
  }
}
