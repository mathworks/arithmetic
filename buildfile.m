function plan = buildfile
% Create a plan from the task functions
plan = buildplan(localfunctions);

% Define the "clean" Task
plan("clean") = matlab.buildtool.tasks.CleanTask;

% Output folder for MEX functions
mexOutputFolder = fullfile("toolbox","derived");

% Compile Cpp source code within cpp/*Mex into MEX functions
foldersToMex = plan.files(fullfile("cpp", "*Mex")).select(@isfolder);
for folder = foldersToMex.paths
    [~, folderName] = fileparts(folder);
    plan("mex:"+folderName) = matlab.buildtool.tasks.MexTask(fullfile(folder, "**/*.cpp"), ...
        mexOutputFolder, ...
        Filename=folderName);
end
plan("mex").Description = "Build MEX functions";

% Define the "check" task
sourceFolder = files(plan, "toolbox");
plan("check") = matlab.buildtool.tasks.CodeIssuesTask(sourceFolder,...
    IncludeSubfolders = true);

% Define the "test" task
testsFolder = files(plan, "tests");
plan("test") = matlab.buildtool.tasks.TestTask(testsFolder,...
    IncludeSubfolders = true, OutputDetail = "terse");

% Make the "test" task the default task in the plan
plan.DefaultTasks = ["mex" "test"];

plan("package")  = matlab.buildtool.tasks.PackageTask();
% Make the "package" task dependent on the "check" and "test" tasks
plan("package").Dependencies = ["mex" "check" "test"];

end
