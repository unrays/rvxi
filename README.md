<br>

<h1 align="center">R V X I</h1>

<p align="center">
  <strong>RV32I RISC-V Processor</strong>
  <br>
  A five-stage, in-order pipeline implemented in SystemVerilog.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/ISA-RV32I-FB016B?style=flat" alt="RV32I">

  <a href="LICENSE">
    <img src="https://img.shields.io/github/license/unrays/rvxi?style=flat&color=4169C1" alt="License">
  </a>
  <a href="https://github.com/unrays/rvxi/releases">
    <img src="https://img.shields.io/github/v/release/unrays/rvxi?color=D18B47&label=Release&style=flat" alt="Release">
  </a>
    
</p>

<br>

<p align="center">
  <a href="#about">About</a> &nbsp;·&nbsp;
  <a href="#architecture">Architecture</a> &nbsp;·&nbsp;
  <a href="#schematics">Schematics</a> &nbsp;·&nbsp;
  <a href="#getting-started">Getting started</a> &nbsp;·&nbsp;
  <a href="#testing">Testing</a>
</p>




## About

My first CPU… and yeah, who would've thought this would happen before 2027! No, but seriously, this didn't just fall out of the sky; I can assure you that a pretty astronomical amount of effort went into this thing.

To give you some context, let's go back a month. It was late October, I had just finished my midterms at university, AND I WAS LOOKING FOR SOMETHING TO DO. Simple enough, all it took was one question: but how does a CPU actually work?

And there you go, that was a month ago, when I first started learning about CPUs! I obviously started looking around for something to base my learning on. Bingo; it didn't take long, after asking an LLM (who do you think I am, of course I didn't go read an AMD spec sheet), before I discovered my first concepts related to CPU architecture.

I started with the basics, the front-end, the back-end, instructions, micro-ops… what, wait a minute; I'm studying the out-of-order architecture of a superscalar CPU… oh well, let's keep going! I'm not even joking, listen, I don't magically know everything, how was I supposed to know? I spent two intensive weeks on this, 3–4 hours a day, a level of discipline rarely witnessed to this day…!

Now that I knew most of the details that literally nobody cares about (register renaming, reorder buffer, physical register file, retirement, speculative execution…), I wanted more, always more. Obviously, the first thing that came to mind: building MY OWN CPU. So, back to square one. In the meantime, I realize that I'm obviously NOT going to implement an x86-64 CPU, so I turn to RISC-V.

Who would've thought a CPU architecture could have such an effect on one man. I started over, relearned all the terminology I had picked up (much of which was specific to x86-64 or particular microarchitectures), and started looking into implementation methods… SystemVerilog… what the hell is that.

NEW SIDE QUEST: learning an RTL language I'd never heard of, one that exists in a completely separate world from more conventional programming languages. The result: one of my greatest discoveries this year. This thing is wonderful.

So now that I was off learning SystemVerilog and RISC-V CPU architecture, surely another variable had to come into play to make things more complicated, right… well, yeah, BUILDING A CPU IS REALLY COMPLEX. I spent three weeks on it, listen carefully, three weeks, averaging 5–8 hours of work per day. I suffered, worked until ridiculous hours… I didn't even know that was humanly sustainable… and here I am, alive, several thousand lines of code later, having compiled it only… 3 times!? Yeah, I have a habit of writing code without even running it.

It's no small thing, it's my first CPU, an ACTUAL CPU, not implemented in just anything, but in SystemVerilog. I'm very proud of it, it was incredibly difficult, I pushed my limits, stuck with it, and I'm certain it was worth it. I'd love to tell you about everything I've learned, experienced, or even endured… but this is STILL A PROJECT README, so feel free to reach out if you want to know more!


<!--

version originale en français que j'ai écrite. La traduction est OK mais je préfère amplement la mienne :)

Mon premier CPU… et oui, qui aurait cru que ça arriverait avant 2027 ! Non, plus sérieusement, ça n'est pas tombé du ciel comme si de rien n'était ; je peux vous assurer qu'il y a eu une quantité assez astronomique d'efforts dans celui-ci.

Afin de mieux contextualiser la chose, revenons un mois dans le passé. C'était fin octobre, je venais de terminer ma mi-session à l'université ET JE ME CHERCHAIS QUELQUE CHOSE À FAIRE. Simple, il suffit d'une seule question : mais comment ça marche, un CPU ?

Voilà, c'était il y a un mois que je débutais mon apprentissage du « CPU » ! J'ai commencé, bien évidemment, par me renseigner à droite à gauche afin de trouver une référence sur laquelle baser mes apprentissages. Bingo ; il ne fallut pas longtemps, en demandant à un LLM (vous me prenez pour qui, évidemment que je suis pas allé lire une spec sheet de chez AMD), pour que je découvre mes premiers concepts en rapport avec l'architecture des CPU.

J'ai débuté avec les concepts de base, le front-end, le back-end, les instructions, les micro-instructions… quoi, attendez ; je suis en train d'étudier l'architecture out-of-order d'un CPU superscalaire… ah bon, bien on continue ! Ce n'est même pas une blague, écoutez, j'ai pas la science infuse, je pouvais pas savoir. J'y ai passé deux semaines intensives, 3-4 h par jour, une discipline comme on en a rarement vu à ce jour… !

Maintenant que je connaissais la majorité des détails qui n'intéressent littéralement personne (register renaming, reorder buffer, physical register file, retirement, speculative execution…), j'en voulais plus, toujours plus. Évidemment, première chose qui me vint en tête : faire MON PROPRE CPU. Ainsi, on fait un retour à zéro. Entre-temps, je me rends compte QUE je vais quand même pas implémenter un CPU x86-64, donc je me tourne vers RISC-V.

Qui aurait cru qu'une architecture CPU pouvait avoir autant d'effet sur un seul homme. Je recommençai de zéro, réappris tous les termes que j'avais assimilés (qui étaient souvent uniques à x86-64 ou à des microarchitectures spécifiques), et j'allai me renseigner sur les méthodes d'implémentation… SystemVerilog… c'est quoi ça.

NOUVELLE SIDE-QUEST : apprendre un langage RTL dont je n'ai jamais entendu parler et qui survit dans un monde totalement à part des langages de programmation plus classiques. Résultat : c'est l'une de mes grandes découvertes de cette année, c'est merveilleux ce truc.

Donc maintenant que j'étais parti apprendre SystemVerilog et l'architecture des CPU RISC-V, il fallait bien qu'une autre variable entre en jeu pour complexifier les choses, hein… eh bien oui, C'EST VRAIMENT COMPLEXE DE FAIRE UN CPU. J'y ai passé trois semaines, écoutez bien, trois semaines, avec une moyenne de travail de 5-8 h par jour. J'ai souffert, travaillé jusqu'à des heures… je savais même pas que c'était humainement maintenable… et puis me voilà, vivant, plusieurs milliers de lignes de code plus tard, en ayant compilé que seulement... 3 fois!? oui, j'ai l'habitude de coder sans même exécuter mon code.

sans compiler une seule fois... quoi!

et puis me voilà, vivant, oui, mais maintenant capable de vous livrer ce projet.

Ce n'est pas rien, c'est mon premier CPU, un VRAI CPU, pas implémenté avec n'importe quoi, implémenté en SystemVerilog. J'en suis très fier, ça a été très difficile, j'ai repoussé mes limites, j'ai tenu le coup et je suis certain que ça en valait le coup. Je serais ravi de vous parler de tout ce que j'ai appris, traversé ou même enduré… mais on reste QUAND MÊME DANS UN README de projet, donc écrivez-moi si vous voulez en savoir plus !

-->




<br>

## Architecture

RVXI uses a five-stage, in-order pipeline with a 32-bit datapath, 32 integer registers, and separate instruction and data memories.

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/pipeline_dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/diagrams/light/pipeline_light.svg">
    <img src="docs/diagrams/light/pipeline_light.svg" alt="Five-stage pipeline" width="680">
  </picture>
  <br>
  <!--<sub>RVXI Pipeline overview</sub>-->
  <sub>Simplified overview of the pipeline</sub>  
 
  <br>
  <br>
</p>



The RTL is organized into 25 modules and 2 packages, with parameterized registers, recursive multiplexers and packed structures connecting the pipeline stages.

<!--
Dedicated units handle forwarding, load-use interlocks, branches, stalls, flushes and exceptions. Exceptions currently halt the processor at write-back; CSR-based trap handling is not implemented.
-->


Dedicated units manage operand forwarding, load-use interlocks, branch resolution, pipeline stalls and flushes, as well as exception dispatch and resolution.

Exceptions currently halt the processor at write-back. CSR-based trap handling is not implemented.

<br>


## Schematics

The following 17 schematics were generated directly from the RTL using [Yosys](https://yosyshq.net/yosys/) and [netlistsvg](https://github.com/nturley/netlistsvg).

<details>
<summary><b>Processor & pipeline</b> <sub>(7)</sub></summary>

<br>

<details>
<summary>Complete processor</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_pipeline.svg">
    <img src="docs/diagrams/light/rvxi_pipeline.svg" alt="Complete processor schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Program counter</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_pc_stage.svg">
    <img src="docs/diagrams/light/rvxi_pc_stage.svg" alt="Program counter schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Instruction fetch</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_if_stage.svg">
    <img src="docs/diagrams/light/rvxi_if_stage.svg" alt="Instruction fetch schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Instruction decode</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rv32i_id_stage.svg">
    <img src="docs/diagrams/light/rv32i_id_stage.svg" alt="Instruction decode schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Execute</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_ex_stage.svg">
    <img src="docs/diagrams/light/rvxi_ex_stage.svg" alt="Execute schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Memory access</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_mem_stage.svg">
    <img src="docs/diagrams/light/rvxi_mem_stage.svg" alt="Memory access schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Write-back</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_wb_stage.svg">
    <img src="docs/diagrams/light/rvxi_wb_stage.svg" alt="Write-back schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<br>

</details>

<details>
<summary><b>Datapath</b> <sub>(2)</sub></summary>

<br>

<details>
<summary>Arithmetic logic unit</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_alu.svg">
    <img src="docs/diagrams/light/rvxi_alu.svg" alt="Arithmetic logic unit schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Register file</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_register_file.svg">
    <img src="docs/diagrams/light/rvxi_register_file.svg" alt="Register file schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<br>

</details>

<details>
<summary><b>Pipeline control</b> <sub>(6)</sub></summary>

<br>

<details>
<summary>RAW dependency detection</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_raw_detection_unit.svg">
    <img src="docs/diagrams/light/rvxi_raw_detection_unit.svg" alt="RAW dependency detection schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Interlock management</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_interlock_management_unit.svg">
    <img src="docs/diagrams/light/rvxi_interlock_management_unit.svg" alt="Interlock management schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Bypass management</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_bypass_management_unit.svg">
    <img src="docs/diagrams/light/rvxi_bypass_management_unit.svg" alt="Bypass management schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Branch management</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_branch_management_unit.svg">
    <img src="docs/diagrams/light/rvxi_branch_management_unit.svg" alt="Branch management schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Pipeline stall</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_pipeline_stall_unit.svg">
    <img src="docs/diagrams/light/rvxi_pipeline_stall_unit.svg" alt="Pipeline stall schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Pipeline flush</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_pipeline_flush_unit.svg">
    <img src="docs/diagrams/light/rvxi_pipeline_flush_unit.svg" alt="Pipeline flush schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<br>

</details>

<details>
<summary><b>Exception handling</b> <sub>(2)</sub></summary>

<br>

<details>
<summary>Exception dispatch</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_exception_dispatch_unit.svg">
    <img src="docs/diagrams/light/rvxi_exception_dispatch_unit.svg" alt="Exception dispatch schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<details>
<summary>Exception resolution</summary>

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/dark/rvxi_exception_resolution_unit.svg">
    <img src="docs/diagrams/light/rvxi_exception_resolution_unit.svg" alt="Exception resolution schematic" width="100%">
  </picture>
  <br>
</p>

</details>

<br>

</details>

All schematics are also available in [`docs/diagrams/`](docs/diagrams/).

<br>








## Getting started

With [Verilator](https://verilator.org/), a C++ toolchain and GNU Make installed:

```sh
git clone https://github.com/unrays/rvxi.git
cd rvxi

verilator --binary --timing --assert --trace -j 4 -Wno-fatal \
  -f rtl.f tests/integration/tb_pipeline.sv --top-module tb_pipeline

./obj_dir/Vtb_pipeline +CASE=smoke
```

For [EDA Playground](https://www.edaplayground.com/), use the [standalone RTL](standalone/cpu.sv) instead of the split sources.

<br>

## Testing

The suite includes [23 unit testbenches](tests/unit/) and [14 processor-level test cases](tests/integration/), covering the datapath, pipeline hazards, memory accesses, control flow and selected exceptions.

These are directed functional tests, not an ISA compliance suite. The integration testbench may report a spurious timeout after `PASS` due to its termination logic.

<br>

---

<p align="center">
    <sub>Copyright © 2026 Félix-Olivier Dumas</sub>
</p>

