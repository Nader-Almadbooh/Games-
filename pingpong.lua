// title:   PingPong
// author:  tererun
// desc:    The simple Pingpong Game
// site:    https://tere.run
// license: MIT License (change this to your license of choice)
// version: 1.0.0
// script:  js

var flag = 0;

function TIC()
{
	cls(0)
	
	if (flag == 0) {
		title();
	} else if (flag == 1) {
		game();
	} else {
		exit();
	}
}

function title() {
 if(btn(4))flag=1;
 print("PRESS A BUTTON TO START",57,100,12);
}



function add_ball() {
	balls[no_of_balls] = [];
	balls[no_of_balls][0] = ballX;
	balls[no_of_balls][1] = ballY;
	balls[no_of_balls][2] = ballVecX;
	balls[no_of_balls][3] = ballVecY;
	color_no_of_balls = Math.round(Math.random()*4.5)
	balls[no_of_balls][4] = colors[color_no_of_balls];
	no_of_balls = no_of_balls + 1; 

}


var leftPlayerY=52;
var rightPlayerY=52;
var ballX=120;
var ballY=68;
var ballVecX=1.5;
var ballVecY=0;


var colors = [2,4,6,10,14]; 
var balls = [];

var no_of_balls = 0; 





var min_balls = 1; 
var max_balls = 5; 

var used_colors = [];



var time_counter = 0;

add_ball()

var i = 0;


function game() {

	time_counter = time_counter + 1 
	i=0;


	rectb(0,0,240,136,12);
	if(btn(0))rightPlayerY-=2;
	if(btn(1))rightPlayerY+=2;
	if(btn(4))leftPlayerY+=2;
	if(btn(5))leftPlayerY-=2;
	if(rightPlayerY<0) rightPlayerY=0;
	if(leftPlayerY<0) leftPlayerY=0;
	if(rightPlayerY>=120) rightPlayerY=120;
	if(leftPlayerY>=120) leftPlayerY=120;

	while (i < no_of_balls) {

		if(Math.floor(balls[i][0])==25&&balls[i][1]>=leftPlayerY&&balls[i][1]<=leftPlayerY+16){
			balls[i][2]=-balls[i][2];
			balls[i][3]=(balls[i][1]-leftPlayerY-8)*0.156;
            sfx(1);
		}else if(Math.floor(balls[i][0])==213&&balls[i][1]>=rightPlayerY&&balls[i][1]<=rightPlayerY+16){
			balls[i][2]=-balls[i][2];
			balls[i][3]=(balls[i][1]-rightPlayerY-8)*0.156;
            sfx(1);
		}

		if(balls[i][1]<0){
			balls[i][3]=-balls[i][3];
			balls[i][1]=1;
		}else if(balls[i][1]>135){
			balls[i][3]=-balls[i][3];
			balls[i][1]=134;
		}
		if(balls[i][0]<0||balls[i][0]>240){

            balls = [];
            no_of_balls = 0;
    
            add_ball()
            i = 0;


		}

	
		balls[i][0]+=balls[i][2];
		balls[i][1]+=balls[i][3];

		rect(balls[i][0],balls[i][1],2,2,balls[i][4]);
	
		i = i + 1;


	

	}

	if ((time_counter % 500 == 0) && (no_of_balls < 5)){
		add_ball()
	}

	

	//rect(24,leftPlayerY,1,16,12);
    spr(0, 20, leftPlayerY, scale= 0.5);
    spr(16, 20, leftPlayerY+8, scale= 0.5);
	//rect(215,rightPlayerY,1,16,12);
    spr(1, 215, rightPlayerY, scale = 0.5);
    spr(17, 215, rightPlayerY+8, scale = 0.5);
}



