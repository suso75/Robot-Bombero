:-[firerobot].

/* Predicates that this particular agent will use */
:-dynamic fact/1.
:-dynamic fire/1.
:-dynamic obstacles/1.
:-dynamic world_size/1.

/* Usually, we want all of them clean before starting... */
things_to_vanish([(fact,1),(fire,1),(obstacles,1),(world_size,1)]).

/* Facts that we want to be true before starting... */
initial_facts([at_start]).

/* This is the list of action that will be executed sequentially at the beginning of each cycle, even before than the test
   of the conditions in the LHS, so if these actions change the conditions, rule firing will be altered accordingly. 
   The actions must be prolog predicates to be invoked without arguments. */
starting_actions([read_sensors]).

/* Now, two things you must know:

   When the rule interpreter starts, the fact 'fact(at_start)' exists in the database so the condition
   at_start will succeed.
   Use it to set things up in one rule (the first to be applied) and then, erase it if you want (you SHOULD want...).

   Also, don't forget to add to the RHS of at least one rule the action insert(at_end) to
   let the robot (and the program) stop. Otherwise, your program will run forever... 
*/

rule stop:
  [1: at_end]
  ==>
  [do([stop])].

rule suicide:
  [1: sensor(batt,dead)]
  ==>
  [insert(at_end)].

rule init:
  [1: at_start]
  ==>
  [eliminate(1),
   true_as_is(world_size(10)),
   true_as_is(obstacles([[2,3],[7,8],[6,3]])),
   insert(no_fire)
  ].

/* REGLAS DE COMPORTAMIENTO */

/* Reglas para apagar fuego por el camino siempre que se pueda seguramente */

/* Regla para saber que queda poca bateria */
rule bateria_baja:
	[1: sensor(batt,low),
	 2: notin(go_to_charge)]
	==>
	[insert(go_to_charge)].
	
/* Regla para comenzar a apagar el fuego */
rule aparece_fuego:
	[1: no_fire]
	==>
	[eliminate(1)].

/* REGLAS PARA IR A CARGAR */

/* regla para buscar baldosa negra al cargar*/

rule buscando_casilla_negra:
	[1: go_to_charge,
	 2: sensor(cell,normal),
	 3: sensor(light,normal),
	 4: sensor(prox,false)]
	 ==>
	 [do([fwd])].

/* Regla para redirigir direccion hacia casilla negra*/
rule encaminando:
	[1: go_to_charge,
	 2: sensor(cell,black),
	 3: sensor(light,normal),
	 4: sensor(prox,false)]
	 ==>
	 [do([turnR])].
	 
/*Regla para encontrar casilla negra*/
rule casilla_negra_encontrada:
	[1: go_to_charge,
	 2: sensor(cell,normal),
	 3: sensor(light,dark),
	 4: sensor(prox,false)]
	 ==>
	 [do([fwd,turnR])].

/* Regla para dar la vuelta en caso de estar delante de pared y querer ir a cargar*/
rule pared_pero_necesito_cargar:
	[1: go_to_charge,
	 3: sensor(light,dark),
	 4: sensor(prox,true)]
	 ==>
	 [do([turnR])].

/* Regla para seguir por las baldosas negras hasta la base */
rule caminando_hacia_base:
	[1: go_to_charge,
	 2: sensor(cell,black),
	 3: sensor(light,dark),
	 4: sensor(prox,false)]
	 ==>
	 [do([fwd])].

/* regla para esquivar obstaculos */
rule obstaculo:
	[1: sensor(cell,normal),
	 2: sensor(prox,true),
	 3: sensor(light,normal)]
	 ==>
	 [do([turnR]),
	  insert(esquivando)].

/*Regla para girar si estamos delante de una pared (sin ir a cargar) */
rule wall:
	[1: sensor(cell,normal),
	 2: sensor(prox,true),
	 3: sensor(light,dark)]
	 ==>
	 [do([turnR])].

/* Regla para terminar de sortear un obstaculo */
rule esquivando_obstaculo:
	[1: esquivando,
	 2: sensor(prox,false),
	 3: notin(sensor(light,bright))]
	 ==>
	[do([fwd,turnL]),
	 eliminate(1)].

/* Regla para detectar fuego en la celda actual pero bateria baja */
rule fuego_pero_baja_bateria:
  [1: sensor(light,bright),
   2: go_to_charge]
  ==>
  [do([turnR]),
   insert(esquivando)].
/* REGLAS PARA AVANZAR */

/* Regla para salir de base despues de haber ido para cargar */
rule salir_de_base_despues_de_cargar:
	[1: sensor(cell,base),
	 2: go_to_charge]
	==>
	[do([fwd]),
	 eliminate(2)].	
	 
/* Regla para salir de base */ 
rule salir_de_base:
	[1: sensor(cell,base)]
	==>
	[do([fwd])].

/* Si notamos temp up nos vamos a por el fuego y marcamos que estamos buscando*/
rule fuego_detectado:
	[1: sensor(temp,up),
	 2: notin(sensor(cell,base)),
	 3: notin(buscando),
	 4: sensor(light,normal)]
	==>
	[insert(buscando)].

/* Si estamos buscando el fuego y no tenemos temp up significa que hay que girar */
rule no_es_por_aqui:
	[1: notin(sensor(temp,up)),
	 2: sensor(cell,normal),
	 3: buscando]
	==>
	[do([turnR])].
	

/* Regla para apagar el fuego en circunstancias normales*/
rule extinguir:
	[1: sensor(light,bright),
	 2: buscando]
	==>
	[do([put-out]),
	 eliminate(2),
	 insert(go_to_charge)].
	 
/* Regla para salir de casilla negra cuando estamos buscando  fuego */  
rule salir_de_casilla_negra:
 [1: sensor(prox,false),
  2: sensor(light,normal),
  3: sensor(cell,black),
  4: buscando]
  ==>
  [do([fwd])].

/*Si estamos buscando el fuego vamos para delante al ver temp up */
rule ir_a_por_fuego:
	[1: sensor(temp,up),
	 2: sensor(cell,normal),
	 3: buscando]
	==>
	[do([fwd])].

/* Regla para apagar el fuego si nos lo encontramos por casualidad*/
rule extinguir_casualmente:
	[1: sensor(light,bright)]
	==>
	[do([put-out]),
	 insert(go_to_charge)].  
	
/* Regla para avanzar si no hay fuego y no estoy en casilla negra */
rule ir_a_patrullar:
	[1: sensor(cell,normal),
	 2: sensor(light,normal),
	 3: sensor(prox,false)]
	 ==>
	 [do([fwd])].

/* Si no estamos esquivando un obstaculo y no notamos temperatura alta, estando en casilla negra nos quedamos buscando el fuego*/
rule patrullando:
	[1: notin(sensor(temp,up)),
	 2: sensor(cell,black)]
	==>
	[do([turnR])].

/* Reglas para avanzar por la casilla negra */
rule entrar_en_casilla_negra:
	 [1: sensor(prox,false),
	  3: sensor(light,dark)]
	 ==>
	 [do([fwd])].

/* Regla para salir de casilla negra (solo salimos si hay fuego) -> entonces si no estamos buscando fuego hay que indicarlo*/
rule salir_de_casilla_negra:
 [1: sensor(prox,false),
  2: sensor(light,normal),
  3: sensor(cell,black),
  4: buscando]
  ==>
  [do([fwd])].

/*Regla para identificar un obstaculo en casilla negra*/
rule obtaculo_raspando_negro:
 [1: sensor(prox,true),
  2: sensor(light,normal),
  3: sensor(cell,black)]
  ==>
  [do([turnR,fwd])].
  
	 

