FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

COPY CloudNativeInventory.slnx ./
COPY CloudNativeInventory.Api/CloudNativeInventory.Api.csproj CloudNativeInventory.Api/
COPY CloudNativeInventory.Tests/CloudNativeInventory.Tests.csproj CloudNativeInventory.Tests/

RUN dotnet restore CloudNativeInventory.slnx

COPY . .

RUN dotnet test CloudNativeInventory.Tests/CloudNativeInventory.Tests.csproj \
    --configuration Release \
    --no-restore

RUN dotnet publish CloudNativeInventory.Api/CloudNativeInventory.Api.csproj \
    --configuration Release \
    --output /app/publish \
    --no-restore \
    /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080

COPY --from=build /app/publish .

USER app

ENTRYPOINT ["dotnet", "CloudNativeInventory.Api.dll"]