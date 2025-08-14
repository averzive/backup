pragma Singleton

import Quickshell

Singleton {
    readonly property string token: "tp_7dfac4c5d7764c2cb20a468d3d53446c" // keyring this later
    readonly property string inboxId: "inbox128360819"

    property var projects: []

    function sync(): var {
        // request all projects
        return requestProjects().then(fetchedProjects => {
            const inbox = getProject(inboxId);
            const newProjects = inbox ? [inbox] : [
                {
                    name: "Inbox",
                    id: inboxId,
                    tasks: []
                }
            ];

            // update projects or add new ones
            fetchedProjects.forEach(fetchedProject => {
                let project = TickTick.getProject(fetchedProject.id);

                if (project) {
                    project.name = fetchedProject.name;
                    newProjects.push(project);
                } else {
                    newProjects.push({
                        id: fetchedProject.id,
                        name: fetchedProject.name,
                        tasks: []
                    });
                }
            });

            // updating projects and getting rid of deleted projects at the same time
            TickTick.projects = newProjects;

            // request each project's data in parallel
            return Promise.all(TickTick.projects.map(project => requestProjectData(project.id)));
        }).then(fetchedProjectsData => {
            const localTasks = [];
            const fetchedTasks = [];

            fetchedProjectsData.forEach(fetchedProjectData => {
                fetchedProjectData.tasks.forEach(fetchedTask => {
                    fetchedTasks.push(fetchedTask);
                    let task = TickTick.getTask(fetchedTask.projectId, fetchedTask.id);

                    // remove duplicate tasks caused by moving a task across projects
                    TickTick.projects.forEach(project => {
                        if (project.id !== fetchedTask.projectId) {
                            const index = project.tasks.findIndex(t => t.id === fetchedTask.id);
                            if (index !== -1) {
                                project.tasks.splice(index, 1);
                            }
                        }
                    });

                    // update tasks or add new ones
                    if (task) {
                        task.title = fetchedTask.title;
                        task.content = fetchedTask.content;
                        task.etag = fetchedTask.etag;
                        task.completed = false; // fetched tasks are always not completed
                    } else {
                        TickTick.getProject(fetchedTask.projectId).tasks.push({
                            id: fetchedTask.id,
                            projectId: fetchedTask.projectId,
                            title: fetchedTask.title,
                            content: fetchedTask.content,
                            etag: fetchedTask.etag,
                            completed: false
                        });
                    }
                });
            });

            // since tasks that were either completed, deleted or moved to trash don't get fetched, we have to track them
            TickTick.projects.forEach(project => {
                project.tasks.forEach(task => {
                    if (!fetchedTasks.some(fetchedTask => fetchedTask.id === task.id)) {
                        localTasks.push(task);
                    }
                });
            });

            TickTick.forceUpdate();

            const promises = [];
            for (const project of TickTick.projects) {
                for (const task of localTasks) {
                    promises.push(TickTick.requestTask(project.id, task.id).catch(() => null));
                }
            }
            return Promise.all(promises);
        }).then(fetchedTasks => {
            console.log("local tasks fetched", fetchedTasks);
            fetchedTasks.forEach(fetchedTask => {
                if (fetchedTask === null)
                    return;

                console.log(fetchedTask.title);
                var task = getTask(fetchedTask.projectId, fetchedTask.id);
                if (task) {
                    if (fetchedTask.etag !== task.etag && task.completed !== (fetchedTask.status === 2)) {
                        task.completed = fetchedTask.status === 2;
                        task.etag = fetchedTask.etag;
                    } else if (fetchedTask.etag !== task.etag) {
                        console.log("so this ran")
                        const index = TickTick.getProject(task.projectId).tasks.findIndex(task => task.id === fetchedTask.id);
                        if (index !== -1) {
                            getProject(task.projectId).tasks.splice(index, 1);
                        }
                        TickTick.forceUpdate();
                    }
                } else {
                    TickTick.getProject(fetchedTask.projectId).tasks.push({
                        id: fetchedTask.id,
                        projectId: fetchedTask.projectId,
                        title: fetchedTask.title,
                        content: fetchedTask.content,
                        etag: fetchedTask.etag,
                        completed: true
                    });

                    TickTick.projects.forEach(project => {
                        if (project.id !== fetchedTask.projectId) {
                            const index = project.tasks.findIndex(t => t.id === fetchedTask.id);
                            if (index !== -1) {
                                project.tasks.splice(index, 1);
                            }
                        }
                    });
                }
            });

            TickTick.forceUpdate();
        });
    }

    function getTask(projectId: string, taskId: string): var {
        var project = getProject(projectId);

        if (project && project.tasks) {
            return project.tasks.find(task => task.id === taskId) || null;
        }

        return null;
    }

    function getProject(projectId: string): var {
        return TickTick.projects.find(project => project.id === projectId) || null;
    }

    function createTask(title: string, projectId: string): var {
        var body = {
            "title": title ? title : "",
            "projectId": projectId ? projectId : inboxId
        };

        return TickTick.httpRequest("POST", "https://api.ticktick.com/open/v1/task", body).then(fetchedTask => {
            TickTick.getProject(fetchedTask.projectId).tasks.push({
                id: fetchedTask.id,
                projectId: fetchedTask.projectId,
                title: fetchedTask.title,
                content: fetchedTask.content,
                completed: false
            });

            TickTick.forceUpdate();
        });
    }

    function completeTask(projectId: string, taskId: string): var {
        return TickTick.httpRequest("POST", "https://api.ticktick.com/open/v1/project/" + projectId + "/task/" + taskId + "/complete").then(() => {
            getTask(projectId, taskId).completed = true;
            TickTick.forceUpdate();
        });
    }

    function uncompleteTask(projectId: string, taskId: string): var {
        var body = {
            "id": taskId,
            "projectId": projectId,
            "status": 0
        };

        return TickTick.httpRequest("POST", "https://api.ticktick.com/open/v1/task/" + taskId, body).then(() => {
            getTask(projectId, taskId).completed = false;
            TickTick.forceUpdate();
        });
    }

    function deleteTask(projectId: string, taskId: string): var {
        return TickTick.httpRequest("DELETE", "https://api.ticktick.com/open/v1/project/" + projectId + "/task/" + taskId).then(() => {
            const index = TickTick.getProject(projectId).tasks.findIndex(task => task.id === taskId);
            if (index !== -1) {
                getProject(projectId).tasks.splice(index, 1);
            }
            TickTick.forceUpdate();
        });
    }

    function requestTask(projectId: string, taskId: string): var {
        return TickTick.httpRequest("GET", "https://api.ticktick.com/open/v1/project/" + projectId + "/task/" + taskId);
    }

    function requestProjectData(projectId: string): var {
        return TickTick.httpRequest("GET", "https://api.ticktick.com/open/v1/project/" + projectId + "/data");
    }

    function requestProjects(): var {
        return TickTick.httpRequest("GET", "https://api.ticktick.com/open/v1/project");
    }

    // required to force property update
    function forceUpdate(): void {
        TickTick.projects = TickTick.projects;
    }

    function httpRequest(method: string, url: string, body: var): var {
        return new Promise((resolve, reject) => {
            var xhr = new XMLHttpRequest();

            xhr.open(method, url, true);
            xhr.setRequestHeader("Authorization", "Bearer " + token);

            xhr.onreadystatechange = () => {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200) {
                        if (xhr.responseText === "")
                            resolve(null);
                        try {
                            resolve(JSON.parse(xhr.responseText));
                        } catch (err) {
                            reject(new Error("Failed to parse response: " + err.message));
                        }
                    } else {
                        reject(new Error("Request failed with status " + xhr.status + ": " + xhr.statusText));
                    }
                }
            };

            xhr.send(body ? JSON.stringify(body) : null);
        });
    }
}
