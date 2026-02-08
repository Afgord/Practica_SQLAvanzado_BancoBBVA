/*
======================================
=      BASE DE DATOS: banco_sql      =
= OBJETIVO: Práctica de SQL Avanzado =
======================================
*/

/*
================================================
=      Christian Lafayette Martínez Pérez      =
=      00000010383                             =
=      Base de Datos Avanzada				   =
================================================
*/

-- Creamos la base de datos BancoBBVA validando que la misma no exista.  Si existe,
-- que nomás nos indique esto pero no finalice la ejecución del script.
CREATE DATABASE IF NOT EXISTS BancoBBVA;

-- Ahora hacemos uso de la base de datos BancoBBVA para comenzar a trabajar en ella.
use BancoBBVA;

-- Procedemos a crear las tablas de la práctica
/*											  
================================================
=      									       =
=      				  TABLAS                   =
=      										   =
================================================
											  */

-- Tabla de Clientes
create table clientes(
	id_cliente int auto_increment primary key,
    nombre varchar(100) not null,
    email varchar(100) not null unique,
    fecha_registro date
);

-- Tabla de Cuentas Bancarias
create table cuentas_bancarias(
	id_cuenta int auto_increment primary key,
    id_cliente int not null,
    tipo_cuenta varchar(50),
    saldo decimal(12,2) check (saldo >= 0),
    fecha_apertura date,
    constraint fk_cuentas_clientes
		foreign key (id_cliente)
        references clientes(id_cliente)
);

-- Tabla de Movimientos
create table movimientos(
	id_movimiento int auto_increment primary key,
    id_cuenta int not null,
    tipo_movimiento varchar(50) not null,  -- Deposito / Retiro / Transferencia
    monto decimal(12,2) check (monto > 0),
    fecha_movimiento datetime default current_timestamp,
    constraint fk_movimientos_cuentas
		foreign key (id_cuenta)
		references cuentas_bancarias(id_cuenta)
);

-- Ahora agregamos datos en las tablas para comenzar la práctica

/* 
================================================
=      									       =
=      		      DATOS DE PRUEBA              =
=      										   =
================================================
											  */

INSERT INTO clientes (nombre, email) VALUES
('Juan Pérez', 'juan@correo.com'),
('María López', 'maria@correo.com'),
('Carlos Gómez', 'carlos@correo.com');

INSERT INTO cuentas_bancarias (id_cliente, tipo_cuenta, saldo) VALUES
(1, 'Ahorro', 5000),
(2, 'Débito', 3000),
(3, 'Ahorro', 10000);

INSERT INTO movimientos (id_cuenta, tipo_movimiento, monto) VALUES
(1, 'Deposito', 2000),
(1, 'Retiro', 500),
(2, 'Deposito', 1500),
(3, 'Retiro', 1000);

/* 
================================================
=      				CONSULTAS				   =
=      		            DE                     =
=      			   VERIFICACIÓN			       =
================================================ 
											  */
SELECT * FROM clientes;
SELECT * FROM cuentas_bancarias;
SELECT * FROM movimientos;


/***********************************************
*************Ahora viene lo chido***************
***********************************************/

/* 
================================================
=      	    ACTIVIDADES A DESARROLLAR    	   =
=      		          POR EL                   =
=      			      ALUMNO			       =
================================================ 
											  */

--       Función definida por el alumno       --
/*
	Crear una FUNCIÓN que reciba un id_cuenta
	y regrese el SALDO CALCULADO a partir de 
    los movimientos.

	Reglas:
		- Deposito suma
		- Retiro resta
		- Usar SUM() y CASE
		- Debe regresar DECIMAL(12,2)

	Nombre sugerido:
		fn_calcular_saldo(id_cuenta INT)
*/

-- comenzamos la construcción de la function fn_calcular_saldo
-- primero abrimos el delimitador
delimiter $$

-- ahora creamos la función, en este caso con el nombre recomendado en el ejercicio
-- y le damos como parámetro de entrada el id de la cuenta
create function fn_calcular_saldo(param_id_cuenta int)

-- definimos el tipo de dato que esperamos como retorno, en este caso un decimal
returns decimal(12, 2)

-- aquí indicamos que nuestra consulta leerá información de la BD, pero la mimsma
-- pudiera retornarnos un valor distinto cada vez por lo que es importante que SQL
-- siempre valide la información y no confíe meramente en su memoria.
reads sql data

-- Comenzamos el bloque donde definiremos la lógica de nuestra función
begin
	
    -- Declaramos la variable var_saldo_total como tipo decimal para realizar los cálculos
    -- correspondiente durante la ejecución de la función.  es una variable temporal.
	declare var_saldo_total decimal(12,2);
    
    -- realizamos la consulta SELECT apoyándonos con la función sum() en la trabajaremos
    -- con cada uno de los tipos de movimientos que el usuario puede realizar.
    select sum(
		
        -- Comenzamos a definir los diferentes escenarios de cada tipo de movimiento
		case
			-- Si el tipo de movimiento es Deposito, entonces se suma el monto ingresado
            -- por el usuario a var_saldo_total
			when tipo_movimiento = 'Deposito' then monto
            
			-- Si el tipo de movimiento es Retiro, entonces se resta el monto ingresado
            -- por el usuario a var_saldo_total
            when tipo_movimiento = 'Retiro' then -monto
            
			-- Si el tipo de movimiento es Transferencia, entonces se resta el monto ingresado
            -- por el usuario a var_saldo_total
            when tipo_movimiento = 'Transferencia' then -monto
            
            -- Si no es un tipo de movimiento válido, se retorna 0 (null).
            else 0
		
        -- Finalizamos el case 
		end
	
    -- Continuamos con la consulta, en definimos que la misma será en la tabla
    -- movimientos con relación al id de la cuenta.
    ) into var_saldo_total
    from movimientos
    where id_cuenta = param_id_cuenta;
    
    -- Si no hubo ningún cambio, se retorna la variable temporal junto con 0.00.
    return ifnull(var_saldo_total, 0.00);

-- Se finaliza la construcción de la función
end $$

-- Por último, cerramos el área delimitada para construir nuestra función.
delimiter ;

--       Vista     
/*
Crear una VISTA que muestre:
- Nombre del cliente
- Tipo de cuenta
- Saldo almacenado
- Total de movimientos realizados

Debe usar JOINs
y simplificar consultas complejas.

Nombre sugerido:
vw_resumen_cuentas
								*/

-- Comenzamos a crear nuestra vista.  En este caso, y para evitar errores futuros, definimos
-- el crear o el remplazar (en caso de existir) la vista vista_resumen_cuentas
create or replace view vista_resumen_cuentas as

-- Ahora procedemo a definir la consulta correspondiente que requerimos nos devuelva nuestra vista.
-- Seleccionamos el nombre de la tabla clientes, el tipo de cuenta y el saldo de la tabla cuentas_bancarias,
-- aprovechamos la función anteriormente creada para calcular el saldo y contamos el total de movimientos
-- de cada cuenta según su ID.
select
	cl.nombre as nombre_cliente,
    cb.tipo_cuenta,
    cb.saldo as saldo_actual,
    fn_calcular_saldo(cb.id_cuenta) as saldo_leido,
    count(mov.id_movimiento) as total_movimientos
from clientes cl
join cuentas_bancarias cb on cl.id_cliente = cb.id_cliente
left join movimientos mov on cb.id_cuenta = mov.id_cuenta
group by cl.id_cliente, cb.id_cuenta, cb.tipo_cuenta, cb.saldo;

/*
------------------------------------------------------------
-- PROCEDIMIENTO ALMACENADO CON TRANSACCIÓN
------------------------------------------------------------
/*
Crear un PROCEDIMIENTO ALMACENADO que:
- Reciba: cuenta_id, tipo_movimiento y monto
- Inserte un nuevo movimiento
- Actualice el saldo de la cuenta
- Use TRANSACCIONES (START TRANSACTION, COMMIT, ROLLBACK)
- Use manejo de errores con DECLARE HANDLER

Reglas:
- Si el retiro es mayor al saldo, cancelar la operación
- No permitir montos negativos

Nombre sugerido:
sp_registrar_movimiento
*/

-- Al igual como hicimos con la función, en el Procedimiento Almacenado
-- tendremos que delimitar la sección en donde la construiremos.
delimiter $$

-- Una vez delimitamos, creamos el procedimiento
create procedure sp_registrar_movimiento(
	
	-- Al procedimiento le debemos definir los parámetros de entrada
    -- y aquí si se tiene que definir que son de entrada mediante "in" +
    -- nombre del parámetro + tipo de dato.
	in param_id_cuenta int,
    in param_tipo varchar(50),
    in param_monto decimal (12,2)
)

-- Ahora indicamos que nuestro SP realizará modificaciones a los datos
-- dentro de nuestra BD
modifies sql data

-- Comenzamos a crear la lógica de nuestro SP.
begin

	-- Declaramos la variable temporal con la que trabajaremos durante la ejecución
    -- de nuestro SP
	declare var_saldo_actual decimal(12,2);
    
    -- Asi mismo, declaramos el manejo de errores iniciales que pudieran ocurrir al
    -- ejecutar el SP
    declare exit handler for sqlexception
		-- Comenzamos el manejo de estos errores
		begin
			-- Si llega a ocurrir, lo primero será proteger la integridad de nuestros datos
            -- realizando rollback de cualquier modificación que pudiera haber ocurrido.
			rollback;
            -- y procedemos a mostrar un error personalizado indicando de lo ocurrido al usuario.
			signal sqlstate '45000' set message_text = "¡ERROR! Ocurrió un error durante la transacción.  La operación fue cancelada.";
		-- finalizamos el manejo del exit handler
		end;
    
    -- comenzamos la transacción de nuestro SP
    start transaction;
    
		-- Realizamos una consulta del saldo según el valor que obtuvimos en
        -- la variable temporal desde la tabla cuentas_bancarias de una cuenta
        -- determinada por su ID para su actualización, bloqueando dicha cuenta
        -- para que no se pueda realizar ninguna transacción mas que la actual
        -- hasta que finalice.
		select saldo into var_saldo_actual 
		from cuentas_bancarias 
		where id_cuenta = param_id_cuenta 
		for update;
		
        -- Si el monto ingresado por el usuario es menor o igual a 0 le indicamos
        -- al usuario que esto no es permitido.
		if param_monto <= 0 then
			signal sqlstate '45000' set message_text = '¡ERROR! El monto debe ser mayor a cero.';
		end if;
		
        -- Si el monto ingresado por el usuario a la hora de desear retirar o transferir fondos
        -- es mayor que su saldo real, se lo indicamos.
		if param_tipo in ('Retiro', 'Transferencia') and var_saldo_actual < param_monto then
			signal sqlstate '45000' set message_text = "¡ERROR! Saldo insuficiente.";
		end if;
	
		-- Si todo sale bien, procedemos a realizar la operación correspondiente según el tipo
        -- de movimimiento
		insert into movimientos (id_cuenta, tipo_movimiento, monto)
		values (param_id_cuenta, param_tipo, param_monto);
		
        -- Si el tipo de movimiento es Deposito, entonces se suma el valor recibido en el parámetro monto
        -- al saldo actual de la cuenta del usuario.
		if param_tipo = 'Deposito' then
			update cuentas_bancarias set saldo = saldo + param_monto where id_cuenta = param_id_cuenta;
		else
        -- Si el tipo de movimiento es Retiro o Transferencia, entonces se resta el valor recibido en el
        -- parámetro monto al saldo actual de la cuenta del usuario.
			update cuentas_bancarias set saldo = saldo - param_monto where id_cuenta = param_id_cuenta;
		end if;
	-- Confirmamos que la transacción se ha realizado de manera correcta
	commit;
-- Finalizamos la ejecución del SP.
end $$
-- Definimos el cierre de la sección delimitada para la construcción de nuestro SP.
delimiter ;
/*
------------------------------------------------------------
-- ÍNDICE
------------------------------------------------------------
Crear un ÍNDICE que optimice
las búsquedas de movimientos por cuenta_id
*/

-- creamos el indice para los movimientos existente según el id de cada cuenta
create index indice_movimientos_cuenta
on movimientos(id_cuenta);

/*
------------------------------------------------------------
-- TRIGGER
------------------------------------------------------------
Crear un TRIGGER que valide
que el monto del movimiento sea mayor a cero
antes de insertar.
*/

-- al igual que con la función y el SP, los triggers también requieren
-- se les delimite el área para su creación.
delimiter $$

-- ahora creamos el disparador que nos servirá como guardia
create trigger tg_validar_monto_positivo

-- que en este caso definiremos su actuar antes de que se intenten realizar
-- inserciones en movimientos 
before insert on movimientos

-- y tiene que revisar línea por línea
for each row

-- aquí comienza la lógica del actuar de nuestro guardian
begin
	
    -- si el nuevo monto definido por el usuario es menor o igual a 0
	if new.monto <= 0 then
		-- mostramos el error correspondiente indicando que esto no es permitido.
		signal sqlstate '45000' set message_text = '¡ERROR! El monto ingresado debe ser mayor a cero.';
	end if;
    
-- finalizamos la ejecución del trigger
end $$

-- cerramos la sección delimitada para la construcción del trigger.
delimiter ;

/*
pruebas
*/

call sp_registrar_movimiento(3, 'Deposito', 2000.00);
select * from vista_resumen_cuentas where saldo_leido < 10000;

INSERT INTO movimientos (id_cuenta, tipo_movimiento, monto) VALUES (1, 'Deposito', -50.00);
INSERT INTO movimientos (id_cuenta, tipo_movimiento, monto) VALUES (1, 'Deposito', 0.00);

CALL sp_registrar_movimiento(1, 'Deposito', 100.00);
CALL sp_registrar_movimiento(1, 'Retiro', 99999.00);
CALL sp_registrar_movimiento(999, 'Deposito', 10.00);

EXPLAIN SELECT * FROM movimientos WHERE id_cuenta = 1;
CALL sp_registrar_movimiento(1, 'Deposito', 100.00);
SELECT * FROM vista_resumen_cuentas WHERE nombre_cliente LIKE '%Juan%';