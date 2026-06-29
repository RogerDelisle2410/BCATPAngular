using BCATPAngular.DataAccess;
using BCATPAngular.Interfaces;
using BCATPAngular.Models;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

namespace BCATPAngular
{
    public class Startup
    {
        public Startup(IConfiguration configuration)
        {
            Configuration = configuration;
        }

        public IConfiguration Configuration { get; }

        public void ConfigureServices(IServiceCollection services)
        {
            services.AddControllersWithViews().AddRazorRuntimeCompilation();

            services.AddDbContext<BCATPDBContext>(options =>
                options.UseSqlServer(Configuration["ConnectionStrings:DefaultConnection"]));

            services.AddTransient<IBcatp, BcatpDataAccessLayer>();
            services.AddTransient<INavy, NavyDataAccessLayer>();
            services.AddTransient<IDewline, DewlineDataAccessLayer>();
            services.AddTransient<IPinetree, PinetreeDataAccessLayer>();
            services.AddTransient<IMidCanada, MidCanadaDataAccessLayer>();
            services.AddTransient<IAirforce, AirforceDataAccessLayer>();
            services.AddTransient<IArmy, ArmyDataAccessLayer>();
            services.AddTransient<IDefunct, DefunctDataAccessLayer>();
            services.AddTransient<ITanks, TanksDataAccessLayer>();
            services.AddTransient<IPlanes, PlanesDataAccessLayer>();
            services.AddTransient<IShips, ShipsDataAccessLayer>();

            services.AddMvc(options => options.EnableEndpointRouting = false);
        }

        public void Configure(IApplicationBuilder app, IWebHostEnvironment env)
        {
            if (env.IsDevelopment())
            {
                app.UseDeveloperExceptionPage();
            }
            else
            {
                app.UseExceptionHandler("/Error");
                app.UseHsts();
            }

            app.UseHttpsRedirection();

            // ⭐ REQUIRED for Angular in wwwroot
            app.UseDefaultFiles();
            app.UseStaticFiles();

            app.UseMvc(routes =>
            {
                routes.MapRoute(
                    name: "default",
                    template: "{controller}/{action=Index}/{id?}");
            });

            // Serve Angular from wwwroot
            app.UseSpa(spa =>
            {
                spa.Options.SourcePath = "ClientApp";

                // No proxy in development for Option B
                // Angular is served from wwwroot
            });
        }
    }
}
