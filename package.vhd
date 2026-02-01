LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

PACKAGE node_types IS
	SUBTYPE nibble IS std_logic_vector(3 DOWNTO 0); --ARRAY(3 DOWNTO 0) OF std_logic;
	SUBTYPE byte   IS std_logic_vector(7 DOWNTO 0); --ARRAY(7 DOWNTO 0) OF std_logic;

	CONSTANT DEFVAL : byte := x"F0";       -- default node frame
	CONSTANT UNDEF  : byte := "XXXXXXXX";  -- undefined values
	CONSTANT HIGH_Z : byte := "ZZZZZZZZ";  -- high impedance
END PACKAGE;