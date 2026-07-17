## General

This is the source code to simulate different RL, Fictitious or Influence models against each other, in different repeated strategic games (Matching Pennies, Hampton et al. 2008, Griessinger et al. 2026), and plot when they converge to Nash equlibrium, how often they win against each other, and how much point they earn.

The code goes with the following article submission: Griessinger, Coricelli, Khamassi (2026). Belief over Reward in Human and AI Competition. An older version of the submitted paper can be found here: https://doi.org/10.1101/346155

## Questions?

Contact Mehdi Khamassi (firstname (dot) lastname (at) sorbonne-universite (dot) fr)

## Quick start

Use either Griessinger2026figureS2-allModels.m, to simulate all models against each other and see the average scores for each pair: point difference, win difference, proportion Nash for Player 1, proportion Nash for Player 2.

Or use Griessinger2026modelVsmodel-allParams.m to simulate a pair of models against each other, for a range of parameter values, and observe the average scores for a pair of parameter values.

After launching the experiments N times, the scripts will plot a series of figures. The script will call several basic functions also present in this repository.

## License

This is free software: you can redistribute it and/or modify it under the terms of the BSD 2-clause License. A copy of this license is provided in [LICENSE.txt](https://github.com/MehdiKhamassi/RepeatedStrategicGames/blob/master/LICENSE).
