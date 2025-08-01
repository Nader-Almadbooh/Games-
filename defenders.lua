-- title:   game title
-- author:  game developer, email, etc.
-- desc:    short description
-- site:    website link
-- license: MIT License (change this to your license of choice)
-- version: 0.1
-- script:  lua

t=0
x=96
y=24

--variables (changed at runtime)

global_x = -120
-- each fire element: 0_x 1_y 2_direction 3_collided := boolean   
beams = {}
enemies = {}
big_enemies = {}
asteroids = {}
explosions = {}
clearing_bombs = {}
no_enemies = 1
no_big_enemies = 0
no_asteroids = 0
frame_counter = 0
ship_speed = 0
score = 0 
game_state = "start"
anim_frame = 0
thrusters = false --whether the player is holding down a movement key
turn_time = 0 -- last time at which the player started turning the ship
level = 1
start_time = 0
n_clearing_bombs = 5

ship = {x = 0, y = 0, n_lives = 5, direction = "right"}

--constants

anim_frame_length = 100 --how often the animation frames on the lasers, enemies, and thrusters should change, in milliseconds
acceleration = 0.08 --how fast the ship accelrates (larger value = higher accel)
max_speed = 3.5 --player speed cap
beam_speed  = 3.3
enemy_speed = 0.7
big_enemy_speed = 0.5
asteroid_speed = 0.6
playfield_width = 1150 --total width available to traverse
turn_speed = 100 --how long it takes the player to turn around, in milliseconds. Only affects the turning animation, not the physics
barrier_left_x = 120 --raw coordinates of leftmost edge of the map
barrier_right_x = playfield_width + 135 --raw coordinates of rightmost edge of the map
outer_box_color = 10 --color of the outer box of the minimap
inner_box_color = 4 --color of the inner box of the minimap (ultimately ended up unused)
minimap_width = 100
minimap_height = 25
minimap_offset = (240-minimap_width)/2 --how much to offset the minimap to make it centered
minimap_conversion_factor_x = minimap_width/playfield_width --fraction to scale x coords by to get accurate positions on the minimap
minimap_conversion_factor_y = minimap_height/111 --same as above for y, hard-coded based on screen area below the top bar, not the prettiest but oh well
explosionDuration = 200 --how long, in milliseconds, it takes for the explosion effect to complete once an enemy dies


function init_ship() 
	ship.x = 120
	ship.y = 60
	ship.n_lives = 5
	ship.direction = "right"
	sfx(1,"C-2",-1,0,10,0)
	start_time = time()
end

function x_input()
	if btn(2) then
		if ship_speed > -1*max_speed then
			ship_speed = ship_speed - acceleration
		end
		if(ship.direction == "right") then
			ship.direction = "left"
			turn_time = time()
		end
		if(thrusters == false) then
			thrusters = true
			sfx(-1,0,0)
			sfx(2,"C-3",-1,0,10,0)
		end
	elseif btn(3) then
		if ship_speed < max_speed then
			ship_speed = ship_speed + acceleration
		end
		if(ship.direction == "left") then
			ship.direction = "right"
			turn_time = time()
		end
		if(thrusters == false) then
			thrusters = true
			sfx(-1,0,0)
			sfx(2,"C-3",-1,0,10,0)
		end
	else
		if ship_speed > 0 then
			ship_speed = ship_speed - acceleration
		elseif ship_speed < 0 then
			ship_speed = ship_speed + acceleration
		end

		if ship_speed < acceleration and ship_speed > -1 * acceleration then
			ship_speed = 0
		end
		if(thrusters == true) then
			thrusters = false
			sfx(-1,0,0)
			sfx(1,"C-2",-1,0,10,0)
		end
	end

	if(global_x <= -0 and global_x >= -playfield_width) then
		global_x = global_x - ship_speed
	elseif global_x > 0 then
		global_x = 0
	else
		global_x = -playfield_width
	end

end

function y_input()

	if btn(0) and ship.y > 25 then ship.y=ship.y-1 end
	if btn(1) and ship.y < 125 then ship.y=ship.y+1 end
end

function draw_ship()
	if (time() < turn_time + turn_speed) then
		spr(18,ship.x,ship.y,0,1,0,0,2,1)
	else
		if ship.direction == "right"
		then
			spr(2,ship.x,ship.y,0,1,0,0,2,1)
		else
			spr(2,ship.x,ship.y,0,1,1,0,2,1)
		end
	end
end

function fire()
    if keyp(48) then
		xOffset = -8
		if ship.direction == "right" then xOffset = 16 end
        beams[#beams +1 ] = {x = ship.x+xOffset, y = ship.y, direction = ship.direction, collided = false }
		sfx(0,"C-5",5,1,15,0)
	end
end 


function draw_beams()
	
	for beam = 1, #beams , 1 do
		
        spr(39+anim_frame%2,beams[beam].x,beams[beam].y,0)	
			
        if beams[beam].direction == "right" and beams[beam].x < 240  then 
            beams[beam].x = beams[beam].x + beam_speed
		elseif beams[beam].direction == "left" and beams[beam].x > 0 then 
            beams[beam].x = beams[beam].x - beam_speed
	    else
			beams[beam].collided = true

		end 
	end 

	for index = 1, #beams , 1 do	
		counter = 0
		if index - counter <= #beams then 
			if beams[index - counter].collided then
				table.remove(beams, index - counter)
				counter = counter + 1 
			end
		end 
	end
end 


function ini_enemies()

	enemies = {}
	big_enemies = {}
	asteroids = {}

	for index = 1, no_enemies , 1 do
		x = math.random(130, 1100)
		y = math.random(20, 100)
		direction = "right"
		dead = false
		enemies[index] = {x = x, y = y, direction = direction, dead = dead, y_speed = 0} 
	end 

	for index = 1, no_big_enemies , 1 do
		x = math.random(130, 1100)
		y = math.random(20, 100)
		direction = "left"
		dead = false
		big_enemies[index] = {x = x, y = y, direction = direction, dead = dead, y_speed = 0} 
	end

	for index = 1, no_asteroids , 1 do
		x = math.random(130, 1100)
		y = math.random(40, 90)
		direction = "left"
		dead = false
		asteroids[index] = {x = x, y = y, direction = direction, dead = dead, y_speed = 0} 
	end 

end 


function draw_enemies()
	
	for index = 1, #enemies , 1 do

		enemy = enemies[index]
		spr(34,enemy.x + global_x ,enemy.y,0,1,0,0,1,2)

	end

	for index = 1, #big_enemies , 1 do

		enemy = big_enemies[index]
		spr(6+anim_frame*2,enemy.x + global_x ,enemy.y,0,1,0,0,2,2)
		
	end

	for index = 1, #asteroids , 1 do

		ast = asteroids[index]
		spr(55,ast.x + global_x ,ast.y,0,1,0,0,2,2)
		
	end

end 

function draw_thrusters()

	if (time() >= turn_time + turn_speed) then
	
		if(thrusters) then
			if(ship.direction == "left") then
				spr(66+anim_frame,ship.x+16,ship.y,0,1,0)
			else
				spr(66+anim_frame,ship.x-8,ship.y,0,1,1)
			end
		else
			if(ship.direction == "left") then
				spr(82+anim_frame,ship.x+16,ship.y,0,1,0)
			else
				spr(82+anim_frame,ship.x-8,ship.y,0,1,1)
			end
		end

	end

end


function update_enemies()

	--Have both types of living enemies move around pseudo-randomly
	calculate_movement(enemies, enemy_speed)
	calculate_movement(big_enemies, big_enemy_speed)
	--Asteroids work differently
	for index = 1, #asteroids, 1 do

		ast = asteroids[index]
		if ast.direction == "right" then
			ast.x = ast.x + asteroid_speed
		else
			ast.x = ast.x - asteroid_speed
		end

		if (ast.x < 120) then ast.direction = "right" end
		if (ast.x > playfield_width + 120) then ast.direction = "left" end

	end


end

function calculate_movement(enemiesArr,speedVal)

	for index = 1, #enemiesArr , 1 do
		
		enemy = enemiesArr[index]
		
		-- updating the x coordinate of each enemy 
		if enemy.direction == "right" then
			enemy.x = enemy.x + speedVal
		else 
			enemy.x = enemy.x - speedVal
		end 
		
		-- changing enemies horizontal direction

		prob = math.random(0, 1000)

		if (prob < 5 or enemy.x < 120 or enemy.x > playfield_width+120) then 
			if enemy.direction == "right" then 
				enemy.direction = "left"
			else 
				enemy.direction = "right"
			end 
		end 

		-- changing enemy's veritcal coordinate

		if frame_counter % 60 == 0 then
			prob = math.random(0,3)
			if prob==0 then
				enemy.y_speed = -0.2
			elseif prob==1 then
				enemy.y_speed = 0.2
			else
				enemy.y_speed = 0
			end
		end

		--updating y coordinate
		if enemy.y < 25 and enemy.y_speed < 0 then
			enemy.y_speed = -1 * enemy.y_speed
		elseif enemy.y > 125 and enemy.y_speed > 0 then
			enemy.y_speed = -1 * enemy.y_speed
		else
			enemy.y = enemy.y + enemy.y_speed
		end

	end

end


function detect_collisions_ship_enemy()
	-- Two types of collisions:
		-- enemy and fire >> destroyes enemy & eliminates fire 
		-- enemy and ship >> destroyes ship and loss of one life. >>> destroyes enemy bumped into  

	-- detecting collitions between enemy and ship 

	--please enjoy this fervent attempt to halfway-generalize some of this code now that we suddenly have multiple enemy types.
	calculate_player_collision(enemies,6,12,1)
	calculate_player_collision(big_enemies,12,12,2)
	calculate_player_collision(asteroids,12,12,3)


end 

function calculate_player_collision(enemiesArr, width, height, enemyType) --type is 1 for regular enemies, 2 for big ones, 3 for asteroids-- determines what happens on collision

	ship_right_side = ship.x + 16 
	ship_left_side = ship.x 


	ship_top_side_1 = ship.y
	ship_top_side_2 = ship.y + 2 
	ship_buttom_side_1 = ship.y + 7 
	ship_buttom_side_2 = ship.y + 6


	for index = 1, #enemiesArr , 1 do
		
		enemy = enemiesArr[index]

		x_collision = false
		y_collision = false

		enemy_right_side = enemy.x + width + global_x
		enemy_left_side = enemy.x + 1 + global_x
		enemy_top_side = enemy.y + 1 
		enemy_buttom_side = enemy.y + height  

		-- detect collisions on x axis 
        -- this is a bit redudnant but the code didn't take well to using "or" 



		-- detecting collision over the x axis 

		if (ship_right_side >= enemy_right_side and ship_left_side <= enemy_right_side) or 
		   (ship_right_side >= enemy_left_side and ship_left_side <=  enemy_left_side)
		   then
			x_collision = true
			
		-- detecting collision on the y axis 
			
		end

		if (ship_top_side_1 <= enemy_top_side and ship_buttom_side_1 >= enemy_top_side) or 
		(ship_top_side_1 <= enemy_buttom_side and ship_buttom_side_1 >=  enemy_buttom_side) or
		(ship_top_side_2 <= enemy_top_side and ship_buttom_side_2 >= enemy_top_side) or 
		(ship_top_side_2 <= enemy_buttom_side and ship_buttom_side_2 >=  enemy_buttom_side) or 
		(ship_top_side_1 >= enemy_top_side and ship_buttom_side_1 <= enemy_buttom_side) or 
		(ship_top_side_2 >= enemy_top_side and ship_buttom_side_2 <= enemy_buttom_side)
		 then
		  y_collision = true
		end 


		if x_collision and y_collision then 
			
			enemy.dead = true
			ship.n_lives = ship.n_lives - 1
			if ship.n_lives == 0 then
				game_state = "game over"
				sfx(-1,0,0)
			end
			ship.x = 120
			ship.y = 60
			ship.direction = "right"
			global_x = -120
			ship_speed = 0
			
		end


	end


end



function detect_collisions_fire_enemy()

	
	calculate_fire_collision(enemies,6,12,1)
	calculate_fire_collision(big_enemies,12,12,2)
	calculate_fire_collision(asteroids,12,12,3)

end



function calculate_fire_collision(enemiesArr,width,height,enemyType)

	for index = 1, #beams , 1 do
	     
		beam = beams[index]
		beam_right_side = beam.x + 7 
		beam_left_side = beam.x 
		beam_top_side = beam.y + 3
		beam_buttom_side= beam.y + 4


		for index = 1, #enemiesArr , 1 do
		
			enemy = enemiesArr[index]
	
			x_collision = false
			y_collision = false
	
			enemy_right_side = enemy.x + width + global_x
			enemy_left_side = enemy.x + 1 + global_x
			enemy_top_side = enemy.y + 1 
			enemy_buttom_side = enemy.y + height  
	
			-- detect collisions on x axis 
			-- this is a bit redudnant but the code didn't take well to using "or" 
	
	
	
			-- detecting collision over the x axis 
	
			if (beam_right_side >= enemy_right_side and beam_left_side <= enemy_right_side) or 
			   (beam_right_side >= enemy_left_side and beam_left_side <=  enemy_left_side)
			   then
				x_collision = true
				
			-- detecting collision on the y axis 
				
			end
	
			if (beam_top_side <= enemy_top_side and beam_buttom_side >= enemy_top_side) or 
			(beam_top_side <= enemy_buttom_side and beam_buttom_side>=  enemy_buttom_side) or
			(beam_top_side >= enemy_top_side and beam_buttom_side <=  enemy_buttom_side) then
			  y_collision = true
			end 
	

			if x_collision and y_collision  then
				if(enemyType ~= 3) then
					enemy.dead = true
				end
				beam.collided = true
				
			end
		 
		end
	
	end

end

function cleanup_dead_enemies()

	for index = 1, #enemies , 1 do	
		counter = 0
		if index - counter <= #enemies then 
			en = enemies[index-counter]
			if en.dead then
				explosions[#explosions + 1] = {explodeStartTime = time(), x = en.x, y = en.y, doneExploding = false}
				table.remove(enemies, index - counter)
				counter = counter + 1
				sfx(3,"D-5",10,2,13,0)
				score = score + 10
			end
		end 
	end

	for index = 1, #big_enemies , 1 do	
		counter = 0
		if index - counter <= #big_enemies then
			b = big_enemies[index-counter]
			if b.dead then
				--splits into two smaller enemies
				
				explosions[#explosions + 1] = {explodeStartTime = time(), x = b.x, y = b.y, doneExploding = false}
				enemies[#enemies+1] = {x = b.x-5, y = b.y, direction = "left", dead = false, y_speed = 0}
				enemies[#enemies+1] = {x = b.x+5, y = b.y, direction = "right", dead = false, y_speed = 0}
				table.remove(big_enemies, index - counter)
				counter = counter + 1
				sfx(3,"D-5",10,2,13,0)
				score = score + 20
			end
		end 
	end

	--even asteroids get cleaned up, because they can be destroyed by colliding with the player.
	--otherwise, if they hit the player at spawn, the player will continuously respawn over the asteroid and game-over.
	for index = 1, #asteroids , 1 do	
		counter = 0
		if index - counter <= #asteroids then 
			if asteroids[index - counter].dead then
				table.remove(asteroids, index - counter)
				counter = counter + 1
				sfx(3,"D-5",10,2,13,0)
			end
		end 
	end

end

function cleanup_dead_beams()

	for index = 1, #beams , 1 do	
		counter = 0
		if index - counter <= #beams then 
			if beams[index - counter].collided then
				table.remove(beams, index - counter)
				counter = counter + 1 
			end
		end 
	end

end

function print_score_lives_level() 

	print("Score: ".. tostring(score), 177, 10,  6) 
	print("Lives: ".. tostring(ship.n_lives), 10, 10,  6) 
	print("Level "..level)
	print("bombs "..tostring(n_clearing_bombs), 177, 3,  6)

	 
end

function update_anim_frame()

	anim_frame = (time()//anim_frame_length)%4 --should alternate 0,1,2,3,0,1,2,3, etc.

end

function debug_prints()

	print("frame: ".. anim_frame, 100, 15,  6)
	print("global x: "..global_x, 100, 30, 6)
	print("time bonus:"..(1000 - (time()-start_time)/150))

end

function display_game_over()

	print("GAME OVER!", 10,50, 2, false, 4) 

	print("Press Fire Button To Continue", 35,80, 12, false, 1)	

end

function check_for_new_game()
	if keyp(48) then
		game_state = "play"
		init_ship()
		no_enemies = 8
		no_big_enemies = 0
		no_asteroids = 0
		n_clearing_bombs = 5
		ini_enemies()
	end 
end

function draw_start_screen()

	spr(192,4,25,0,3,0,0,9,3)
	print("Press Fire Button To Start",45,100, 12, false, 1)

end

function draw_barriers()

	barrier_left_x_current =  barrier_left_x + global_x
	barrier_right_x_current = barrier_right_x + global_x


	--draws the left barrier in chunks of 4 down the screen, which cycle their sprites with the frame counter
	for index = 0, 3, 1 do
		sprite_index_to_draw = 138 + (16*anim_frame) + (16*index)
		spr(sprite_index_to_draw,barrier_left_x_current, 34*index, 0, 1, 0, 0, 1, 4)
	end
	--repeat for right barrier
	for index = 0, 3, 1 do
		sprite_index_to_draw = 138 + (16*anim_frame) + (16*index)
		spr(sprite_index_to_draw, barrier_right_x_current, 34*index, 0, 1, 0, 0, 1, 4)
	end

end

function draw_minimap()

	--black bar across top
	rect(0,0,240,25,0)


	--draws outer box (adds a pixel on each side to ensure the player dot doesn't leave the box)
	rect(minimap_offset-1,0,minimap_width+2,1,outer_box_color) --top edge
	rect(minimap_offset-1,0,1,25,outer_box_color) --left edge
	rect(minimap_offset-1,25,minimap_width+2,1,outer_box_color) --bottom edge
	rect(minimap_offset+minimap_width,0,1,25,outer_box_color) --right edge

	--player dot
	player_dot_x = minimap_offset + (-global_x*minimap_conversion_factor_x)
	player_dot_y = (ship.y*minimap_conversion_factor_y) - 4
	rect(player_dot_x, player_dot_y, 1, 1, 11)

	--enemy dots (same process as player dot but for each enemy)
	for index = 1, #enemies , 1 do	
		currentEnemy = enemies[index]
		enemy_dot_x = minimap_offset + ((currentEnemy.x - 120)* minimap_conversion_factor_x)
		enemy_dot_y = (currentEnemy.y * minimap_conversion_factor_y) - 4
		rect(enemy_dot_x, enemy_dot_y, 1, 1, 9)
	end

	--big enemy dots
	for index = 1, #big_enemies , 1 do	
		currentEnemy = big_enemies[index]
		enemy_dot_x = minimap_offset + ((currentEnemy.x - 120)* minimap_conversion_factor_x)
		enemy_dot_y = (currentEnemy.y * minimap_conversion_factor_y) - 4
		rect(enemy_dot_x, enemy_dot_y, 1, 1, 8)
	end

	--asteroid dots
	for index = 1, #asteroids , 1 do	
		currentEnemy = asteroids[index]
		enemy_dot_x = minimap_offset + ((currentEnemy.x - 120)* minimap_conversion_factor_x)
		enemy_dot_y = (currentEnemy.y * minimap_conversion_factor_y) - 4
		rect(enemy_dot_x, enemy_dot_y, 1, 1, 2)
	end

end


function check_for_level_clear()

	if (#enemies == 0 and #big_enemies == 0) then
		if (level < 5) then
			game_state = "level clear"
			level = level + 1
			sfx(-1,0,0)
		else
			game_state = "game won"
			sfx(-1,0,0)
		end
	end

end

function display_level_clear()

	print("LEVEL CLEAR!", 20,50, 6, false, 3) 

	print("Press Fire Button To Advance", 38,80, 12, false, 1)	

end

function check_for_level_advance()

	if keyp(48) then

		if(level == 2) then
			no_enemies = 15
			no_big_enemies = 0
			no_asteroids = 0
		elseif(level == 3) then
			no_enemies = 9
			no_big_enemies = 4
			no_asteroids = 0
		elseif(level == 4) then
			no_enemies = 13
			no_big_enemies = 0
			no_asteroids = 5
		elseif(level == 5) then
			no_enemies = 10
			no_big_enemies = 6
			no_asteroids = 5
		end

		ini_enemies()
		global_x = -120
		game_state = "play"

	end

end

function update_and_draw_explosions()

	for index = 1, #explosions, 1 do
		ex = explosions[index]
		if(time() - ex.explodeStartTime > explosionDuration) then
			ex.doneExploding = true
		elseif(time() - ex.explodeStartTime > explosionDuration/2) then
			spr(73,ex.x+global_x,ex.y,0,1,0,0,2,2)
		else
			spr(57,ex.x+global_x+4,ex.y+4,0,1,0,0,1,1)
		end

	end

	--cleanup

	for index = 1, #explosions , 1 do	
		counter = 0
		if index - counter <= #explosions then 
			if explosions[index - counter].doneExploding then
				table.remove(explosions, index - counter)
				counter = counter + 1 
			end
		end 
	end

end

function display_game_won()
	cls(0)
	print("YOU WIN!", 30,40, 4, false, 4)
	time_bonus = 1000 - (time() - start_time)/150
	time_bonus = math.floor(time_bonus)
	if(time_bonus < 0) then time_bonus = 0 end
	totalScore = score + 200*ship.n_lives + time_bonus
	print("Your total score: "..totalScore, 50,70, 12, false, 1)
	print("Press Fire Button To Replay", 40,90, 12, false, 1)
	game_state = "wait for new game"	

end

function clear_screen()

	-- clearing enemies within screen 

	for index = 1, #enemies, 1 do 
		enemy = enemies[index]
		if (enemy.x + global_x >= 0 and enemy.x + global_x < 240 and enemy.y > 0 and enemy.y < 136) then
			enemy.dead = true
		end
	end

	for index = 1, #beams, 1 do 
		beam = beams[index]
		if (beam.x >= 0 and beam.x < 240 and beam.y > 0 and beam.y < 136) then
			beam.collided= true
		end
	end

	cleanup_dead_enemies()
	cleanup_dead_beams()


end 


function clearing_bombs_manager()

		-- checking for added bombs 
		if (keyp(63) and n_clearing_bombs > 0) then
			clearing_bombs[#clearing_bombs + 1 ] = {x = ship.x, y = ship.y, frames = 15, exploded = false} 
			n_clearing_bombs = n_clearing_bombs - 1
		end

		
		-- diplaying bombs 
		for index = 1, #clearing_bombs, 1 do
			bomb  = clearing_bombs[index]
			if (bomb.frames > 0) then 
				spr(76,bomb.x,bomb.y,0,1,0,0,1,1)
				bomb.frames = bomb.frames - 1
				if (bomb.y < 136) then 
				  bomb.y = bomb.y + 1
				  
				end
			else  
				bomb.exploded = true
						-- checking for added bombs 
			if (keyp(63) and n_clearing_bombs > 0) then
				clear_screen()
			end

				
			end

	
		end
	


end


function TIC()

	if (game_state == "play") then
		cls(0)
		frame_counter = frame_counter + 1
		x_input()
		y_input()
		fire() 
		map(0,0, 200, 17, global_x, 0)
		

		update_enemies()
		detect_collisions_ship_enemy()
		detect_collisions_fire_enemy()
		cleanup_dead_enemies()
		cleanup_dead_beams()
		check_for_level_clear()

		update_anim_frame()
		draw_ship()
		draw_thrusters()
		draw_beams()   -- also updates the beams' positions  
		draw_enemies()
		update_and_draw_explosions()
		draw_barriers()
		clearing_bombs_manager()
		
		
		draw_minimap()
		print_score_lives_level()
		--debug_prints()

	elseif(game_state == "start") then

		cls()
		draw_start_screen()
		check_for_new_game()

	elseif (game_state == "game over") then
		
		display_game_over()
		check_for_new_game()
		
	elseif (game_state == "level clear") then
		display_level_clear()
		check_for_level_advance()

	elseif (game_state == "game won") then
		display_game_won()

	elseif (game_state == "wait for new game") then
		check_for_new_game()
	end


 
end
