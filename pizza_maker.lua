-- title:   game title
-- author:  game developer, email, etc.
-- desc:    short description
-- site:    website link
-- license: MIT License (change this to your license of choice)
-- version: 0.1
-- script:  lua


--variables (changed at runtime)

game_state = "welcome page"
frame_counter = 0
playfield_width = 240
min_ingredients_count = 4 
min_number_of_collects = 20
max_ingredients_count = 6
order_display_width = 50
order_generated = 0
ingredient_count_limits = {}
min_falling_ingredients = 1 
max_falling_ingredients = 5     
falling_speed = 0.7
score = 0
order_completed = false
available_ingredients = {}
special_ingredients = {}
ingredients_total = 1
required_catches = 0 
map_x = 0 
map_y = 0   
no_action_time = 2*60


level = 5
allowed_number_of_lives = 5
lives = allowed_number_of_lives
pizza = {x = 100, y = 110, speed = 1.5}

-- how many frames before it generates more falling ingredients 
ingredient_generation_frequency = 40

-- The order is a collection of ingredients each with a number. So it must be a dictionary 
order = {}

-- each element of this list will be {name, x, y}
falling_ingredients = {}






toppings = {"tomato", "olive", "cheese", "onion", "zucchini", "baizal", "sausage", "papparoni","pinapple", "tofu", "seitan"} 


sprite_info =  {pizza = {id = 131, w = 2, h = 2}, 
               tomato = {id = 17, w = 1, h = 1 }, 
			   olive= {id = 19, w =1 , h=1}, 
			   cheese = {id= 21, w = 2, h = 1}, 
			   sausage = {id= 26, w = 1, h = 2}, 
			   zucchini = {id= 71, w = 1, h = 2}, 
			   baizal = {id= 73, w = 1, h = 1}, 
			   papparoni = {id= 24, w = 1, h = 1}, 
			   onion = {id= 69, w = 1, h = 1}, 
			   pinapple = {id= 65, w = 1, h = 1}, 
			   tofu = {id= 67, w = 1, h = 1}, 
			   seitan = {id= 28, w = 1, h = 1} 
			}


function check_input()

    if game_state == "play" then 

        if btn(3) and(pizza.x < 220) then 
            pizza.x  = pizza.x + pizza.speed
        
        elseif btn(2) and (pizza.x > 8) then 
            pizza.x = pizza.x - pizza.speed

        elseif btnp(0) then 
            
            if level < 5 then 
                level = level + 1
                reset_parameters()
                
            end  

        elseif btnp(1) then 
            if level > 1 then 
                level = level - 1 
                reset_parameters()
            end 
        elseif btn(4) then
         game_state = "you won"
         reset_parameters()

        end

    elseif game_state == "welcome page" then 
        if btn(3) then 
            game_state = "play"
            level = 1
        end

    elseif game_state == "game over" or game_state == "you won" then 
        if no_action_time < 1 then 
                if btn(0) then 
                    game_state = "play"
                    reset_parameters()
                elseif btn(3) and level < 5 then 
                    level = level + 1
                    game_state = "play"
                    reset_parameters()
                elseif btn(2) and level > 1 then 
                    level = level - 1
                    game_state = "play"
                    reset_parameters()

                elseif btn(1) then 
                    game_state = "play"
                    reset_parameters()

                    

                end
                

        else 
            no_action_time = no_action_time - 1

         end 
    end  

end



function draw_pizza()
	spr(sprite_info["pizza"].id, pizza.x, pizza.y, 0, 1, 0, 0, sprite_info["pizza"].w, sprite_info["pizza"].h)
end


function print_lives_level() 

	print("Level: ".. tostring(level), 30 + 10, 10,  11)
	print("Lives: ".. tostring(lives), 30 + 70, 10,  11) 
   --print("ingredients: ".. tostring(#order), 70, 15,  6) 
    --print("caught: ".. tostring(score), 70, 25,  6) 
    --print("catches: ".. tostring(required_catches), 70, 35,  6) 


    --print(order[2]["name"], 10, 5 + 10 ,  6)  
	 
end

--This function is computationally costly and should only be used when the user catches something to menimize its use
function sort_order_ingredients()
    table.sort(order, function(a, b) return a.count < b.count end)

end

function distribute_catch_count()


     
    -- allocate 30%of the catches to meet: sasusage & papproni 

    
    catch_quota = math.floor(0.3*required_catches)
    catches_left  = required_catches - catch_quota


    index = 1


    if #special_ingredients > 0 then 
        while catch_quota > 0 do 
            ingredient = order[index]


            for special_ingredient  = 1, #special_ingredients, 1 do 
                if ingredient.name == special_ingredients[special_ingredient] then 
                                
                        if catch_quota > #special_ingredients then
                            upper_limit = math.floor(catch_quota/#special_ingredients)

                        else
                            upper_limit = catch_quota

                        end 


                        random_number = math.random(1, upper_limit)
                        ingredient.required_count = ingredient.required_count + random_number 
                        catch_quota = catch_quota - random_number 


                end
            end 

            if index == #order then 
                index = 1
            else
                index = index + 1
            end


         end

    end 
     
    index = 1

    max_catches_left = catches_left
   
    while catches_left > 0 do
        ingredient = order[index]

        if catches_left > ingredients_total then
            upper_limit = math.floor(catches_left/ingredients_total)

        else
            upper_limit = catches_left

        end 


        random_number = math.random(1, upper_limit)
        ingredient.required_count = ingredient.required_count + random_number
        catches_left = catches_left - random_number


        if index == #order then 
            index = 1
        else
            index = index + 1
        end



    end 


end 

function generate_order()

    order[#order + 1 ] = {name = "cheese", count = 0,  required_count = 0}

    
    if level == 5 then 
        required_catches = math.random(30, 50)
        distribute_catch_count()
        order_generated = 1
        return 

    end 

    if #special_ingredients > 0 then

    for ingredient = 1, #special_ingredients, 1 do 
        
        order[#order + 1 ] = {name = special_ingredients[ingredient], count = 0,  required_count = 0}

    end 
end

    additional_ingredients = math.random(2, #available_ingredients )


    ingredients_total = #order + additional_ingredients

    required_catches = math.random(ingredients_total *2, ingredients_total* 5 )

    
    
         
        
    for index = 1 , additional_ingredients , 1 do
        
        random_choice = math.random(1, #available_ingredients)
        order[#order + 1] = {name = available_ingredients[random_choice], count = 0, required_count = 0}
        table.remove(available_ingredients, random_choice)

    end

  
    
    --Code to distribute number of required catches between ingredients 

    distribute_catch_count()


	-- add function to assign count to each ingrendient 


    order_generated = 1

end 

-- testing 
function print_order()
    space = 20
    for index = 1, #order, 1 do
    print(order[index].name, 10, 5 + space ,  6)

    space = space + 20
    end
end


function display_order()

    right_edge = 190
    top_edge = 10

    width = order_display_width
    height = #order * 10 
    sprite_width = 8
    sprite_adjusted_width = 10
    sprite_adjusted_height = 11


    x = right_edge
    y =top_edge


    print("Order", x, y,  6)
    print("_______", x, y+4,  6)


    y = y +  15

 
     for ingredient_index = 1, #order, 1 do
 
         ingredient = order[ingredient_index]
         spr(sprite_info[ingredient.name].id, x, y, 0, 1, 0, 0, sprite_info[ingredient.name].w, sprite_info[ingredient.name].h) 
         print(""..tostring(ingredient.count).."/"..tostring(ingredient.required_count), x + 8*2, y,  6)
 
         y = y +  sprite_info[ingredient.name].h * sprite_adjusted_height
 
 
     end 
 
 

    --[[
    for x = right_edge, right_edge + width  , sprite_width do 
        for y = top_edge, top_edge - height, -sprite_width do
            spr(259, x, y, 0, 1, 0, 0, 1, 1)  
        end   
    end 
	]]

    --[[
    ingredient_index = 0
    for x = right_edge, (right_edge + sprite_adjusted_width), sprite_adjusted_width do 
        for y = top_edge, (top_edge - sprite_adjusted_height*#order), -sprite_adjusted_height do
            if ingredient_index < #order then 
                ingredient_index = ingredient_index + 1
                ingredient = order[ingredient_index].name
                spr(sprite_info[ingredient].id, x, y, 0, 1, 0, 0, sprite_info[ingredient].w, sprite_info[ingredient].h) 
            end 

        end   
    end

    ]]

 


end

function generate_falling_ingredients()



    if frame_counter % ingredient_generation_frequency == 0 then 

        n_ingredients = math.random(min_falling_ingredients, max_falling_ingredients)

        for index = 1, n_ingredients, 1 do

            random_index = math.random(1, #toppings)
            x =  math.random(20, 220)

            falling_ingredients[#falling_ingredients + 1] = {name = toppings[random_index], x = x, y = -5, caught = false }

        end 

       -- falling_ingredients[#falling_ingredients + 1] = {name = }

        ingredient_generation_frequency = math.random(frame_counter + 40, frame_counter + 60 * 3)
    end 



end 

function draw_falling_ingredients()
    
    for index = 1, #falling_ingredients, 1 do

        ingredient = falling_ingredients[index].name
        x = falling_ingredients[index].x
        y = falling_ingredients[index].y
        spr(sprite_info[ingredient].id, x, y, 0, 1, 0, 0, sprite_info[ingredient].w, sprite_info[ingredient].h) 
        

    end 

end 

function update_order(ingredient_name)

    
    -- check if ingredient is in order--- update ingredient count and take lives if required count is exceeded
    for i, ingredient in ipairs(order) do
        if ingredient_name == ingredient.name then
            ingredient.count = ingredient.count + 1 
            if ingredient.required_count < ingredient.count then 
                lives = lives - 1 
            end 
            -- quite after element is found
            return 
        end
    end
    
    -- if ingredient isn't found in order, take one life 
    lives = lives - 1

end 
        
function update_ingredient_location_and_cleanup()

    counter = 0  


    for index = 1, #falling_ingredients, 1 do

        ingredient = falling_ingredients[index-counter]

        falling_ingredients[index-counter].y = ingredient.y + falling_speed
        

        if ingredient.y > 125 or ingredient.caught then 
            table.remove(falling_ingredients, index-counter)
            counter = counter + 1
        end

    end 

end

function detect_caught_ingredients()

    for index = 1, #falling_ingredients, 1 do

        ingredient = falling_ingredients[index]

        ing_bottom_edge = ingredient.y + 8 * sprite_info[ingredient.name].h
        ing_right_edge = ingredient.x + 8 *  sprite_info[ingredient.name].w
        ing_left_edge = ingredient.x

        if (ing_bottom_edge > pizza.y and ((ing_right_edge > pizza.x and ing_left_edge < pizza.x) or 
                                           (ing_right_edge > pizza.x + 16 and ing_left_edge < pizza.x + 16) or
                                           (ing_left_edge > pizza.x and ing_right_edge < pizza.x + 16)))

        then
            falling_ingredients[index].caught = true
            update_order(ingredient.name)
             

        end 



    end 


end 

function check_end_of_game()


    -- if player lost 
    if lives < 1 then 
        -- print_game over 
        -- Print #of correct ingredients that were caught 
        -- Ask if player wants to repeat level 
        -- if not ... go to main page of levels
        game_state = "game over"


    -- if player finsihed collecting the order    
    elseif order_completed then 

        game_state = "you won"


    end 


end 


function check_if_order_is_completed()
    
    order_completed = true

    for index = 1, #order, 1 do 
        
        if order[index].count < order[index].required_count then 
            order_completed = false
            return 
        end 
        

    end 

end 

function set_level_parameters()
    

    if level == 1 then

        available_ingredients = {"tomato", "olive", "onion", "zucchini", "baizal", "sausage", "papparoni","pinapple", "tofu", "seitan"}
        special_ingredients = {}

        map_x = 120 
        map_y = 1
        falling_speed = 0.5

        -- cheese is a mandatory component of every order and is already added to the order beforehand

    elseif level == 2 then 
         -- meat lovers 

         available_ingredients = {"tomato", "pinapple", "onion", "baizal"}

         special_ingredients = {"sausage", "papparoni"} 
         map_x = 30 
         map_y = 0
         falling_speed = 0.6


        
    elseif level == 3 then 
        -- vegetarian & vegan  

        available_ingredients = {"olive",  "onion", "baizal", "seitan"}

        special_ingredients = {"zucchini", "tofu", "tomato"} 

        map_x = 60
        map_y = 0
        falling_speed = 0.7




    elseif level == 4 then 
        
        available_ingredients = {"tomato", "olive", "onion", "baizal", "zucchini"}

        special_ingredients = {"tofu", "seitan"}

        map_x = 90
         
        map_y = 0
        falling_speed = 0.8
        pizza.speed = 1.7

        
    
    elseif level == 5 then 
        available_ingredients = {"tomato", "olive",  "onion", "baizal", "zucchini"}
        special_ingredients = {"cheese"}

        map_x = 150 
        map_y = 0
        falling_speed = 0.9
        pizza.speed = 2.2




        
     
        
    end  


end 

function draw_logo(x, y) 

    x_initial_value = x

 
    counter = 0
  
    for sprite_id = 353, 415,  1 do
        
        spr(sprite_id, x, y, 0, 1, 0, 0, 1, 1)
        counter = counter + 1

        x = x + 8 
        if counter % 16 == 0 then 
            x = x_initial_value
            y = y + 8

        end 
        

    end
     
        


end 

function draw_ingredients()

    x = 20
    y = 90
    flipper = 1

    
    for index  = 1, #toppings, 1 do 
        ingredient = toppings[index]
        spr(sprite_info[ingredient].id, x, y , 0, 1, 0, 0, sprite_info[ingredient].w, sprite_info[ingredient].h)
        x = x + sprite_info[ingredient].w * 8 + 10
        flipper = - 1 * flipper



    end 



end 

function calculate_successfull_catches()

    accomulator = 0 

    for index = 1, #order, 1  do 
        ingredient = order[index]
        
        if ingredient.count < ingredient.required_count then 
            accomulator = accomulator + ingredient.count
        else 
            accomulator = accomulator + ingredient.required_count

        end 
    end 

    return accomulator


end

function reset_parameters()

    lives = allowed_number_of_lives 
    order = {}
    falling_ingredients = {}
    pizza.x = 100
    pizza.y = 110
    order_completed = false 
    order_generated = 0
    no_action_time = 2*60
    available_ingredients = {}
    special_ingredients = {}
    set_level_parameters()


end 

function TIC()

	if (game_state == "play") then
		

		frame_counter = frame_counter + 1
        

		cls(0)
        set_level_parameters()
		map(map_x, map_y, 200, 17, 0, 0)
        check_input()
		draw_pizza()

        
        if order_generated ~= 1 then
        generate_order()
        end
       
		
		print_lives_level()
        display_order()
        --sort_order_ingredients()
        --print_order() -- for testing
        generate_falling_ingredients()
        draw_falling_ingredients()
        update_ingredient_location_and_cleanup()
        detect_caught_ingredients()
        check_if_order_is_completed()
        check_end_of_game()
        

    elseif game_state == "welcome page" then 
        cls(0)
        map(0, 0, 200, 17, 0, 0)
        print("Welcome to...", 10, 20, 6, false, 1)

        draw_logo(70,40)
        draw_ingredients()
        print("... Click the right arrow", 100, 120, 6) 
        print(" to PLAY", 140, 130, 6) 
        check_input()

    elseif game_state == "game over" or game_state == "you won" then
        
        
        cls(0)
        map(map_x, map_y, 200, 17, 0, 0)
        if game_state == "game over" then 
            print("GAME OVER", 50, 50, 2, false, 3)
        else 
            print("CONGRADULATIONS", 30, 50, 2, false, 2)


        end
        --draw_logo(10, 10)
        print("successfull catches: ".. tostring(calculate_successfull_catches()), 70, 80, 6) 
        print("retry: up arrow", 70, 90, 6) 
        print("next level: right arrow", 70, 100, 6) 
        print("previous level: left arrow", 70, 110, 6) 
        check_input()

        
        

 



		
	
		
	end 

 
end
