return {
	"emrearmagan/atlas.nvim",
	dependencies = {
		"nvim-tree/nvim-web-devicons", -- optional but recommended
		"MeanderingProgrammer/render-markdown.nvim", -- optional but recommended
		"esmuellert/codediff.nvim", -- optional (PullRequest diff)
		"sindrets/diffview.nvim", -- optional (PullRequest diff - alternative)
	},
	opts = {
		pulls = {
			diff = {
				open_cmd = "AtlasDiff",
			},

			repo_config = {
				-- Maps `workspace/repo` to local paths. Used for checkout, diffs, and custom actions.
				paths = {
					["toddle-edu/web-app"] = "/Users/hk/toddle/projects/web-app",
				},
			},

			providers = {
				github = {
					cache_ttl = 300,

					---@type AtlasGitHubViewConfig[]
					views = {
						{
							name = "My PRs",
							key = "1",
							layout = "plain",
							search = "author:@me sort:updated-desc",
						},
						{
							name = "Team",
							key = "2",
							layout = "compact",
							search = "org:your-org sort:updated-desc",
						},
						{
							name = "Repo",
							key = "3",
							layout = "plain",
							search = "repo:your-org/your-repo",
						},
					},
					bookmarks = {
						key = "S", -- default
						label = "Search", -- default
						items = {
							["Drafts"] = "is:pr is:draft author:@me",
							["Recently merged"] = "is:pr is:merged author:@me sort:updated-desc",
							["Review requested"] = "is:pr is:open review-requested:@me",
						},
					},
				},
			},
		},
		issues = {
			providers = {
				---@type AtlasJiraIssuesConfig
				jira = {}, -- See configuration below
				---@type AtlasGitHubIssuesConfig
				github = {}, -- See configuration below
				---@type AtlasGitLabIssuesConfig
				gitlab = {}, -- See configuration below
			},
		},
	},
}
