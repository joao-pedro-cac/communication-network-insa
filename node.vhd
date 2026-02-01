LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY node IS
	GENERIC (
		ADDR_SRC  : nibble;                -- source address
		ADDR_DEST : nibble                 -- destination address
	);
	PORT (
		CLK      : in  std_logic;          -- clock signal
		TR_IN    : in  byte;               -- frame input
		TR_OUT   : out byte := DEFVAL;     -- frame output
		TEST_IN  : in  std_logic;          -- auto-test command
		TEST_OK  : out std_logic := '0';   -- auto-test result
		ENV_MESS : in  std_logic;          -- message transmission command
		MESS_IN  : in  nibble;             -- message to be sent
		MESS_OUT : out nibble := x"0"      -- message received
	);
END ENTITY;

ARCHITECTURE arch OF node IS
	SIGNAL int_val : byte := x"F0";        -- internal memory
	SIGNAL addr_in : nibble;
	SIGNAL msg_in  : nibble;
BEGIN
	testStatus : PROCESS(CLK) BEGIN
	If rising_edge(CLK) THEN
		IF (TEST_IN = '1' AND TR_IN = ADDR_SRC & x"C") THEN
			TEST_OK <= '1';
		ELSE
			TEST_OK <= '0';
		END IF;
	END IF;
	END PROCESS;

	-- INSERT INTERNAL MEMORY!!!!!!!!!!!!!!

	behaviour : PROCESS(CLK) BEGIN
		IF rising_edge(CLK) THEN
			TR_OUT  <= int_val;

			IF (TEST_IN = '1') THEN
				TR_OUT <= ADDR_SRC & x"C";
			ELSIF (TR_IN /= UNDEF AND TR_IN /= HIGH_Z AND TR_IN(7 DOWNTO 4) /= x"F") THEN
				IF (TR_IN(7 DOWNTO 4) /= ADDR_SRC) THEN   -- address mismatch
					int_val <= TR_IN;
				ELSIF (msg_in /= x"C") THEN     -- address match (in case it's not a test)
					int_val  <= TR_IN;
					MESS_OUT <= TR_IN(3 DOWNTO 0);
					TR_OUT   <= DEFVAL;
				END IF;



			ELSIF (ENV_MESS = '1') THEN -- AND TR_IN(7 DOWNTO 4) = x"F") THEN
				int_val <= TR_IN;
				TR_OUT  <= ADDR_DEST & MESS_IN;
			ELSE
				TR_OUT <= x"F0";
			END IF;














			-- OLD VERSION
--			IF (TEST_IN = '1') THEN
--				TR_OUT <= ADDR_SRC & x"C";
--			ELSIF (TR_IN /= UNDEF AND TR_IN /= HIGH_Z AND addr_in /= x"F") THEN
--				IF (addr_in /= ADDR_SRC) THEN   -- address mismatch
--					TR_OUT   <= TR_IN;
--				ELSIF (msg_in /= x"C") THEN     -- address match (in case it's not a test)
--					MESS_OUT <= msg_in;
--					TR_OUT   <= DEFVAL;
--				END IF;
--			ELSIF (ENV_MESS = '1') THEN
--				TR_OUT <= ADDR_DEST & MESS_IN;
--			ELSE
--				TR_OUT <= x"F0";
--			END IF;
		END IF;
	END PROCESS;
END ARCHITECTURE;