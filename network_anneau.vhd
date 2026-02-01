LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY network_anneau IS
    GENERIC (
        N : integer := 3    -- 1 < N ? 5
    );
    PORT (
        CLK : in std_logic;

--Seuls les coins supérieur gauche et inférieur droit sont orientés vers l'extérieur.
        TR_IN_ext   : in  byte;
        TR_OUT_ext  : out byte;

        TEST_IN_ext : in  std_logic;
        TEST_OK_ext : out std_logic;

        ENV_MSG_ext  : in  std_logic;
        MESS_IN_ext  : in  nibble;
        MESS_OUT_ext : out nibble
    );
END ENTITY;


ARCHITECTURE structural OF network_anneau IS


-- Connexions internes en anneau (cadres)
	TYPE trame_matrix IS ARRAY (0 TO N-1, 0 TO N-1) OF byte;
  	SIGNAL TR_LINK : trame_matrix;

-- Matrices de contrôle et de messages
    	TYPE bit_matrix IS ARRAY (0 TO N-1, 0 TO N-1) OF std_logic;
    	TYPE msg_matrix IS ARRAY (0 TO N-1, 0 TO N-1) OF nibble;

    	SIGNAL TEST_IN_mat   : bit_matrix;
    	SIGNAL TEST_OK_mat   : bit_matrix;
    	SIGNAL ENV_MSG_mat   : bit_matrix;
    	SIGNAL MESS_IN_mat   : msg_matrix;
    	SIGNAL MESS_OUT_mat  : msg_matrix;

--tous les n?uds partagent les mêmes adresses
    	CONSTANT ADR_SRC  : nibble := x"5";
    	CONSTANT ADR_DEST : nibble := x"8";

BEGIN

    gen_i : FOR i IN 0 TO N-1 GENERATE
    BEGIN
        gen_j : FOR j IN 0 TO N-1 GENERATE
        BEGIN

            node_ij : ENTITY work.node
                GENERIC MAP (
                    ADDR_SRC  => ADR_SRC,
                    ADDR_DEST => ADR_DEST
                )
                PORT MAP (
                    CLK      => CLK,

                    -- Liaison transversale annulaire (anneau)
                    TR_IN  => TR_LINK(i, j),
                    TR_OUT => TR_LINK(i, (j+1) MOD N), 
                    --MOD N :Elle revient automatiquement à 0 lorsqu'elle atteint l'extrême droite.

                    TEST_IN  => TEST_IN_mat(i,j),
                    TEST_OK  => TEST_OK_mat(i,j),

                    ENV_MESS => ENV_MSG_mat(i,j),
                    MESS_IN  => MESS_IN_mat(i,j),
                    MESS_OUT => MESS_OUT_mat(i,j)
                );

        END GENERATE gen_j;
    END GENERATE gen_i;

--Coin supérieur gauche : N?ud d'entrée unique
	TR_LINK(0,0) <= TR_IN_ext;
    	TEST_IN_mat(0,0) <= TEST_IN_ext;
    	ENV_MSG_mat(0,0) <= ENV_MSG_ext;
    	MESS_IN_mat(0,0) <= MESS_IN_ext;

--Coin inférieur droit : N?ud de sortie unique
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


