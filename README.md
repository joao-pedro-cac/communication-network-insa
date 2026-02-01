# Ring-Shaped Node Network
This is a VHDL implementation of a [ring network](https://en.wikipedia.org/wiki/Ring_network) composed of nodes. It was developed with Ziyi Song as a project for the VHDL course at INSA Rennes.

Each node is a synchronous subsystem with an internal memory, an auto-test feature, a personal address and another node's address. The network is then implemented as a _generic_ circuit in a circular (ring-shaped) fashion.

---

File organisation:

- `package.vhd`: auxiliary package containing frequently used constants and types
- `node.vhd`: node's entity and architecture
- `tbNode.vhd`: node's testbench
- `network_anneau.vhd`: generic NxN (1 < N < 5) ring network whose I/O pins are those of two opposing nodes (**upper left** and **lower right**)
- `tb_network_Q3.vhd`: testbench for the generic ring network
- `network_anneau_Q4.vhd`: improved version of the ring network in which every node has a unique address
- `tb_network_Q4.vhd`: testbench for the improved ring network
- `network_anneau_Q5.vhd`: final version of the ring network
- `tb_network_Q5.vhd`: testbench for the final version

**Note:** `Project.pdf` is the project explanation's PDF file. Although the system's behaviour differs slightly from the supposed one, it is still highly acceptable, as the project's goal was to create a similar and consistent network system.
