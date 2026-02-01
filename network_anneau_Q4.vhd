LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY network_anneau_Q4 IS
    GENERIC (
        N : integer := 3  
    );
    PORT (
        CLK : in std_logic;

        TR_IN_ext   : in  byte;
        TR_OUT_ext  : out byte;

        TEST_IN_ext : in  std_logic;
        TEST_OK_ext : out std_logic;

        ENV_MSG_ext  : in  std_logic;
        MESS_IN_ext  : in  nibble;
        MESS_OUT_ext : out nibble;

	ADDR00_SRC : out nibble;
	ADDR00_DST : out nibble;
	ADDR01_SRC : out nibble;
	ADDR01_DST : out nibble;
	ADDR11_SRC : out nibble;
	ADDR11_DST : out nibble;
	ADDR22_SRC : out nibble;
	ADDR22_DST : out nibble

    );
END ENTITY;

ARCHITECTURE structural OF network_anneau_Q4 IS

-- Connexions internes en anneau (cadres)
    TYPE trame_mat IS ARRAY (0 TO N-1, 0 TO N-1) OF byte;
    SIGNAL TR_LINK : trame_mat;

-- Matrices de contrôle et de messages
    TYPE bit_mat IS ARRAY (0 TO N-1, 0 TO N-1) OF std_logic;
    TYPE msg_mat IS ARRAY (0 TO N-1, 0 TO N-1) OF nibble;

    SIGNAL TEST_IN_mat  : bit_mat;
    SIGNAL TEST_OK_mat  : bit_mat;
    SIGNAL ENV_MSG_mat  : bit_mat;
    SIGNAL MESS_IN_mat  : msg_mat;
    SIGNAL MESS_OUT_mat : msg_mat;

--Tableau d'adresses (maximum 4×4)
    TYPE adr_mat IS ARRAY (0 TO 3, 0 TO 3) OF nibble;
    CONSTANT ADR_TABLE : adr_mat := (
        (x"0",  x"1",  x"3",  x"4"),
        (x"C",  x"2",  x"4",  x"5"),
        (x"B",  x"6",  x"5",  x"6"),
        (x"A",  x"9",  x"8",  x"7")
    );


BEGIN
	ADDR00_SRC <= ADR_TABLE(0,0);
	ADDR00_DST <= ADR_TABLE(N-1, N-1);

	ADDR01_SRC <= ADR_TABLE(0,1);
	ADDR01_DST <= ADR_TABLE(N-1, N-2);
	
	ADDR11_SRC <= ADR_TABLE(1,1);
	ADDR11_DST <= ADR_TABLE(N-2, N-2);
	
	ADDR22_SRC <= ADR_TABLE(2,2);
	ADDR22_DST <= ADR_TABLE(0,0);

--Génération de n?uds N×N (règles d'adressage Q4)
    gen_i : FOR i IN 0 TO N-1 GENERATE
    BEGIN
        gen_j : FOR j IN 0 TO N-1 GENERATE
        BEGIN

            node_ij : ENTITY work.node
                GENERIC MAP (
                    -- Adress actuelle
                    ADDR_SRC  => ADR_TABLE(i,j),

                    -- Adresse cible = point symétrique
                    ADDR_DEST => ADR_TABLE(N-1-i, N-1-j)
                )
                PORT MAP (
                    CLK      => CLK,

                    TR_IN  => TR_LINK(i,j),
                    TR_OUT => TR_LINK(i, (j+1) MOD N),

                    TEST_IN  => TEST_IN_mat(i,j),
                    TEST_OK  => TEST_OK_mat(i,j),

                    ENV_MESS => ENV_MSG_mat(i,j),
                    MESS_IN  => MESS_IN_mat(i,j),
                    MESS_OUT => MESS_OUT_mat(i,j)
                );

        END GENERATE gen_j;
    END GENERATE gen_i;

--Entrée externe en haut à gauche (0,0)
    TR_LINK(0,0)      <= TR_IN_ext;
    TEST_IN_mat(0,0) <= TEST_IN_ext;
    ENV_MSG_mat(0,0) <= ENV_MSG_ext;
    MESS_IN_mat(0,0) <= MESS_IN_ext;

--La sortie extérieure inférieure droite est (N-1, N-1).
    TR_OUT_ext   <= TR_LINK(N-1, N-1);
    TEST_OK_ext  <= TEST_OK_mat(N-1, N-1);
    MESS_OUT_ext <= MESS_OUT_mat(N-1, N-1);

--Tous les autres n?uds sont quiet (TEST=0, ENV=0)
    gen_quiet_i : FOR i IN 0 TO N-1 GENERATE
    BEGIN
        gen_quiet_j : FOR j IN 0 TO N-1 GENERATE
        BEGIN
            quiet_cond : IF NOT ((i = 0 AND j = 0) OR (i = N-1 AND j = N-1)) GENERATE
            BEGIN
                TEST_IN_mat(i,j) <= '0';
                ENV_MSG_mat(i,j) <= '0';
                MESS_IN_mat(i,j) <= x"0";
            END GENERATE quiet_cond;
        END GENERATE gen_quiet_j;
    END GENERATE gen_quiet_i;

END ARCHITECTURE;
