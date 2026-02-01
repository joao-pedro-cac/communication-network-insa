-- NODE TESTBENCH:
-- This file is a testbench for the "node" entity
-- To use it properly, run the simulation for 30 clock cycles (default: 3000 ns)

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY testbench IS
END ENTITY;

ARCHITECTURE simulation OF testbench IS
	CONSTANT CLOCK_PERIOD : time := 100 ns;   -- clock cycle period

	SIGNAL msg_trame_in  : nibble;
	SIGNAL msg_trame_out : nibble;
	SIGNAL message_in    : nibble;
	SIGNAL message_out   : nibble;
	SIGNAL adr_trame_in  : nibble;
	SIGNAL adr_trame_out : nibble;
	SIGNAL trame_in      : byte;
	SIGNAL trame_out     : byte;
	SIGNAL clk           : std_logic := '0';
	SIGNAL test_in       : std_logic;
	SIGNAL env_msg       : std_logic;
	SIGNAL test_ok       : std_logic;
	SIGNAL state_node    : string(1 TO 8) := "default ";

	COMPONENT node IS
		GENERIC (
			ADDR_SRC  : nibble;            -- source address
			ADDR_DEST : nibble             -- destination address
		);
		PORT (
			CLK      : in  std_logic;      -- clock signal
			TR_IN    : in  byte;           -- frame input
			TR_OUT   : out byte := x"F0";  -- frame output
			TEST_IN  : in  std_logic;      -- auto-test command
			TEST_OK  : out std_logic;      -- auto-test result
			ENV_MESS : in  std_logic;      -- message transmission command
			MESS_IN  : in  nibble;         -- message to be sent
			MESS_OUT : out nibble          -- message received
		);
	END COMPONENT;
BEGIN
	-- UUT (Unit Under Test)
	uut : node
	GENERIC MAP (
		ADDR_SRC  => x"5",
		ADDR_DEST => x"8"
	) PORT MAP (
		CLK      => clk,
		TR_IN    => trame_in,
		TR_OUT   => trame_out,
		TEST_IN  => test_in,
		TEST_OK  => test_ok,
		ENV_MESS => env_msg,
		MESS_IN  => message_in,
		MESS_OUT => message_out
	);


	-- driving signals
	clk <= NOT(clk) AFTER CLOCK_PERIOD / 2;

	adr_trame_in  <= trame_in(7 DOWNTO 4);
	msg_trame_in  <= trame_in(3 DOWNTO 0);

	adr_trame_out <= trame_out(7 DOWNTO 4);
	msg_trame_out <= trame_out(3 DOWNTO 0);

	message_in <= x"E";


	-- processes
	statusMessage : PROCESS(CLK) BEGIN
		IF rising_edge(CLK) THEN
			IF (TEST_IN = '1') THEN
				state_node <= "test    ";
			ELSIF (trame_in /= UNDEF AND trame_in /= HIGH_Z AND adr_trame_in /= x"F") THEN
				state_node <= "tr_trame";
			ELSIF (env_msg = '1') THEN
				state_node <= "tr_msg  ";
			ELSE
				state_node <= "default ";
			END IF;
		END IF;
	END PROCESS;


	inputFrame : PROCESS BEGIN
		trame_in <= x"31";
		WAIT FOR (5 * CLOCK_PERIOD);

		trame_in <= x"5C";
		WAIT FOR (3 * CLOCK_PERIOD);

		trame_in <= x"F0";
		WAIT FOR (4 * CLOCK_PERIOD);

		trame_in <= x"C3";
		WAIT FOR (4 * CLOCK_PERIOD);

		trame_in <= x"59"; 
		WAIT FOR (6 * CLOCK_PERIOD);

		trame_in <= x"F0";
		WAIT FOR (8 * CLOCK_PERIOD);
	END PROCESS;

	testInputSignal : PROCESS BEGIN
		test_in <= '0';
		WAIT FOR (2 * CLOCK_PERIOD);
		test_in <= '1';
		WAIT FOR (7 * CLOCK_PERIOD);
		test_in <= '0';
		WAIT FOR (21 * CLOCK_PERIOD);
	END PROCESS;

	sendMessageSignal : PROCESS BEGIN
		env_msg <= '0';
		WAIT FOR (12 * CLOCK_PERIOD);
		env_msg <= '1';
		WAIT FOR (16 * CLOCK_PERIOD);
		env_msg <= '0';
		WAIT FOR (2 * CLOCK_PERIOD);
	END PROCESS;
END ARCHITECTURE;